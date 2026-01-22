const router = require('express').Router();
const bcrypt = require('bcryptjs');
const User = require('../models/user');

// 🔢 GERAR Nº DE VOLUNTÁRIO
function gerarNumero() {
  return Math.floor(100000000 + Math.random() * 900000000).toString();
}

// 📝 REGISTO
router.post('/register', async (req, res) => {
  try {
    const { email, password } = req.body;

    const existe = await User.findOne({ email });
    if (existe) {
      return res.status(409).json({ msg: 'Conta já existe' });
    }

    const hash = await bcrypt.hash(password, 10);

    const novo = new User({
      ...req.body,
      password: hash,
      voluntarioNumero: gerarNumero(),
      validade: '12/26',
      historico: [],
    });

    await novo.save();
    res.status(201).json({ msg: 'Criado com sucesso' });
  } catch (e) {
    console.log(e);
    res.status(500).json({ msg: 'Erro no servidor' });
  }
});

// 🔐 LOGIN
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ email });
    if (!user) {
      return res.status(401).json({ msg: 'Credenciais inválidas' });
    }

    const ok = await bcrypt.compare(password, user.password);
    if (!ok) {
      return res.status(401).json({ msg: 'Credenciais inválidas' });
    }

    res.status(200).json({ msg: 'Login OK' });
  } catch (e) {
    res.status(500).json({ msg: 'Erro no servidor' });
  }
});

// 👤 BUSCAR UTILIZADOR
router.get('/user/:email', async (req, res) => {
  const user = await User.findOne({ email: req.params.email });
  if (!user) return res.status(404).json({ msg: 'Não encontrado' });
  res.json(user);
});

module.exports = router;
