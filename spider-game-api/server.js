const express = require('express');
const { Pool } = require('pg');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const app = express();
app.use(express.json({limit:'20kb'}));
const pool = new Pool({ connectionString: process.env.DATABASE_URL, ssl: process.env.DATABASE_URL ? { rejectUnauthorized:false } : false });
const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) throw new Error('JWT_SECRET environment variable is required');
async function init(){
  await pool.query(`CREATE TABLE IF NOT EXISTS players (
    id BIGSERIAL PRIMARY KEY, username VARCHAR(20) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  )`);
  await pool.query(`CREATE TABLE IF NOT EXISTS scores (
    id BIGSERIAL PRIMARY KEY, player_id BIGINT NOT NULL REFERENCES players(id) ON DELETE CASCADE,
    score INTEGER NOT NULL CHECK(score BETWEEN 0 AND 100000), created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  )`);
}
function tokenFor(p){return jwt.sign({sub:String(p.id),username:p.username},JWT_SECRET,{expiresIn:'30d'});}
function auth(req,res,next){
  const raw=(req.headers.authorization||'').replace(/^Bearer /,'');
  try{const data=jwt.verify(raw,JWT_SECRET);req.player=data;next();}
  catch{return res.status(401).json({error:'Нужен вход в аккаунт'});}
}
app.get('/healthz',(_,res)=>res.json({ok:true,service:'SPIDER GAME API'}));
app.post('/api/register',async(req,res)=>{
  try{
    const username=String(req.body.username||'').trim();
    const password=String(req.body.password||'');
    if(!/^[a-zA-Z0-9_]{3,20}$/.test(username))return res.status(400).json({error:'Логин: 3–20 символов, латиница, цифры или _'});
    if(password.length<8||password.length>72)return res.status(400).json({error:'Пароль должен быть от 8 до 72 символов'});
    const hash=await bcrypt.hash(password,12);
    const q=await pool.query('INSERT INTO players(username,password_hash) VALUES($1,$2) RETURNING id,username',[username,hash]);
    const player=q.rows[0];res.status(201).json({token:tokenFor(player),player:{id:player.id,username:player.username}});
  }catch(e){if(e.code==='23505')return res.status(409).json({error:'Такой логин уже занят'});console.error(e);res.status(500).json({error:'Ошибка сервера'});}
});
app.post('/api/login',async(req,res)=>{
  try{
    const username=String(req.body.username||'').trim(),password=String(req.body.password||'');
    const q=await pool.query('SELECT id,username,password_hash FROM players WHERE username=$1',[username]);
    if(!q.rowCount||!await bcrypt.compare(password,q.rows[0].password_hash))return res.status(401).json({error:'Неверный логин или пароль'});
    const p=q.rows[0];res.json({token:tokenFor(p),player:{id:p.id,username:p.username}});
  }catch(e){console.error(e);res.status(500).json({error:'Ошибка сервера'});}
});
app.post('/api/scores',auth,async(req,res)=>{
  const score=Number(req.body.score);
  if(!Number.isInteger(score)||score<0||score>100000)return res.status(400).json({error:'Некорректный счёт'});
  try{await pool.query('INSERT INTO scores(player_id,score) VALUES($1,$2)',[req.player.sub,score]);res.status(201).json({ok:true});}
  catch(e){console.error(e);res.status(500).json({error:'Не удалось сохранить результат'});}
});
app.get('/api/leaderboard',async(_,res)=>{
  try{const q=await pool.query(`SELECT p.username,MAX(s.score)::int AS score FROM scores s JOIN players p ON p.id=s.player_id GROUP BY p.id,p.username ORDER BY score DESC LIMIT 50`);res.json({leaderboard:q.rows});}
  catch(e){console.error(e);res.status(500).json({error:'Не удалось загрузить рейтинг'});}
});
const port=process.env.PORT||10000;
init().then(()=>app.listen(port,()=>console.log('SPIDER GAME API listening on '+port))).catch(e=>{console.error(e);process.exit(1);});
