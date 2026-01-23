const express = require('express');
const router = express.Router();
const User = require('../models/user');

router.get('/:email', async (req, res) => {
  try {
    const user = await User.findOne({ email: req.params.email }).select('-password');
    if (!user) {
      return res.status(404).json({ msg: 'NAO_ENCONTRADO' });
    }
    res.json(user);
  } catch (err) {
    console.error('GET USER ERROR:', err);
    res.status(500).json({ msg: 'Erro no servidor' });
  }
});

module.exports = router;