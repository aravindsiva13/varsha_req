
const path = require('path');
const fs = require('fs');


exports.create = async (req, res) => {
  try {
    const { clientName, portal, clientPhoneNumber, clientMailId, clientAddress, branch, machineId, expiryPoDate } = req.body;

    let validatedDate = null;
    if (expiryPoDate) {
      const [day, month, year] = expiryPoDate.split('/');
      validatedDate = `${year}-${month.padStart(2, '0')}-${day.padStart(2, '0')}`;
    }

    let filePath = null;
    if (req.file) {
      filePath = `uploads/pomapping/${req.file.filename}`;
    }

    const data = await req.db.POMapping.create({
      clientName,
      clientPhoneNumber,
      portal,
      clientMailId,
      clientAddress,
      branch,
      machineId,
      expiryPoDate: validatedDate,
      uploadFile: filePath
    });

    res.status(201).json(data.get({ plain: true }));

  } catch (err) {
    console.error("Create error:", err);
    res.status(500).json({ error: "Failed to create entry." });
  }
};


exports.getList = async (req, res) => {
  try {
   
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 5;
    const offset = (page - 1) * limit;

    
    const { count, rows } = await req.db.POMapping.findAndCountAll({
      limit: limit,
      offset: offset,
      order: [['id', 'ASC']],
    });

    res.json({
      data: rows,
      pagination: {
        totalItems: count,
        totalPages: Math.ceil(count / limit),
        currentPage: page,
        limit: limit
      }
    });

  } catch (err) {
    console.error("Get list error:", err);
    res.status(500).json({ error: "Internal server error." });
  }
};


exports.download = async (req, res) => {
  try {
    const { id } = req.params;
    const po = await req.db.POMapping.findByPk(id);

    if (!po || !po.uploadFile) {
      return res.status(404).json({ error: "File not found for this record." });
    }

    const filePath = path.resolve(po.uploadFile);

    if (!fs.existsSync(filePath)) {
      return res.status(404).json({ error: "File not found on server." });
    }

    res.download(filePath);

  } catch (err) {
    console.error("Download error:", err);
    res.status(500).json({ error: "Download failed." });
  }
};
