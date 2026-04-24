const express = require('express');
const router = express.Router();
const db = require('../db');

function getTenantId(req) {
  const tenantId = Number.parseInt(req.header('x-tenant-id'), 10);

  if (!Number.isInteger(tenantId) || tenantId <= 0) {
    return null;
  }

  return tenantId;
}

// List all users for the workforce manager
router.get('/', async (req, res) => {
  try {
    const tenantId = getTenantId(req);

    if (tenantId === null) {
      return res.status(400).json({ error: 'Missing or invalid tenant context.' });
    }

    // Tenant-scoped query; still exposes fields until later audit items are fixed.
    const { rows } = await db.query('SELECT * FROM users WHERE tenant_id = $1', [tenantId]);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to retrieve users.' });
  }
});

// Single user profile view
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const tenantId = getTenantId(req);

    if (tenantId === null) {
      return res.status(400).json({ error: 'Missing or invalid tenant context.' });
    }

    const { rows } = await db.query('SELECT * FROM users WHERE id = $1 AND tenant_id = $2', [id, tenantId]);
    
    if (rows.length === 0) {
      return res.status(404).json({ error: 'User not found.' });
    }
    
    res.json(rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to find user.' });
  }
});

module.exports = router;
