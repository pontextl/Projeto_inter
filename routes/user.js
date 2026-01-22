const express = require('express');
const router = express.Router();
const User = require('../models/user');

router.get('/:email', async (req, res) => {
  const user = await User.findOne({ email: req.params.email });
  if (!user) {
    return res.status(404).json({ msg: 'NAO_ENCONTRADO' });
  }
  res.json(user);
});

module.exports = router;
