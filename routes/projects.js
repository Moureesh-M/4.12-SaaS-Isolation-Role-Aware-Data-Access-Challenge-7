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

// List projects across the entire system
// Tenant context is required so the query cannot leak cross-tenant data.
router.get('/', async (req, res) => {
  try {
    const tenantId = getTenantId(req);

    if (tenantId === null) {
      return res.status(400).json({ error: 'Missing or invalid tenant context.' });
    }

    const { rows } = await db.query('SELECT * FROM projects WHERE tenant_id = $1', [tenantId]);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to find projects.' });
  }
});

// Specific project details
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const tenantId = getTenantId(req);

    if (tenantId === null) {
      return res.status(400).json({ error: 'Missing or invalid tenant context.' });
    }

    const { rows } = await db.query('SELECT * FROM projects WHERE id = $1 AND tenant_id = $2', [id, tenantId]);
    
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Project not found.' });
    }
    
    res.json(rows[0]);
  } catch (err) {
    console.err(err);
    res.status(500).json({ error: 'Failed to retrieve project info.' });
  }
});

module.exports = router;
