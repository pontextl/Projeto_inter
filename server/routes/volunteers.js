const express = require('express');
const router = express.Router();
const Volunteer = require('../models/volunteer');

// GET /api/volunteers - lista todas as oportunidades
router.get('/', async (req, res) => {
  try {
    const items = await Volunteer.find().sort({ createdAt: -1 });
    res.json(items);
  } catch (err) {
    console.error('❌ ERRO GET VOLUNTEERS:', err);
    res.status(500).json({ msg: 'Erro no servidor', error: err.message });
  }
});

// GET /api/volunteers/:id - obter one
router.get('/:id', async (req, res) => {
  try {
    const item = await Volunteer.findById(req.params.id);
    if (!item) return res.status(404).json({ msg: 'Não encontrado' });
    res.json(item);
  } catch (err) {
    console.error('❌ ERRO GET VOLUNTEER:', err);
    res.status(500).json({ msg: 'Erro no servidor', error: err.message });
  }
});

// POST /api/volunteers - criar nova oportunidade
// Nota: se quiseres proteger esta rota (apenas admin) adiciona autenticação depois.
router.post('/', async (req, res) => {
  try {
    const { title, description, imageUrl, location, date, capacity } = req.body;

    if (!title || !description) {
      return res.status(400).json({ msg: 'title e description são obrigatórios' });
    }

    const volunteer = new Volunteer({
      title,
      description,
      imageUrl: imageUrl || '',
      location: location || '',
      date: date ? new Date(date) : null,
      capacity: capacity ? Number(capacity) : 0,
    });

    const saved = await volunteer.save();
    console.log('✅ Volunteer criado:', saved._id, saved.title);
    return res.status(201).json(saved);
  } catch (err) {
    console.error('❌ ERRO CREATE VOLUNTEER:', err);
    res.status(500).json({ msg: 'Erro no servidor', error: err.message });
  }
});

module.exports = router;