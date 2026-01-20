const express = require('express');
const bcrypt = require('bcryptjs');
const User = require('../models/user');

const router = express.Router();

router.post('/register', async (req, res) => {
  const hash = await bcrypt.hash(req.body.password, 10);
  try {
    await User.create({ ...req.body, password: hash });
    res.sendStatus(200);
  } catch {
    res.sendStatus(400);
  }
});

router.post('/login', async (req, res) => {
  const user = await User.findOne({ email: req.body.email });
  if (!user) return res.sendStatus(400);

  const ok = await bcrypt.compare(req.body.password, user.password);
  if (!ok) return res.sendStatus(400);

  res.sendStatus(200);
});

module.exports = router;
