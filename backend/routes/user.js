const express = require('express');
const router = express.Router();
const User = require('../models/user');

router.get('/:email', async (req, res) => {
  try {
    const email = req.params.email?.trim().toLowerCase();
    const user = await User.findOne({ email }).select('-password').lean();
    if (!user) {
      return res.status(404).json({ ok: false, msg: 'Utilizador não encontrado' });
    }
    return res.json({ ok: true, user });
  } catch (err) {
    console.error('GET USER ERROR:', err);
    return res.status(500).json({ ok: false, msg: 'Erro no servidor', error: err.message });
  }
});

module.exports = router;