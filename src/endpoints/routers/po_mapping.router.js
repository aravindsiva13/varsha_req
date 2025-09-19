// const router = require("express").Router();
// const controller = require("../controllers/po_mapping.controllers");
// const multer = require("multer");
// const path = require("path");

// const storage = multer.diskStorage({
//   destination: (req, file, cb) => {
//     cb(null, "uploads/pomapping"); // folder to store files
//   },
//   filename: (req, file, cb) => {
//     const uniqueName =
//       Date.now() + "-" + Math.round(Math.random() * 1e9) + path.extname(file.originalname);
//     cb(null, uniqueName);
//   }
// });
// const upload = multer({ storage: storage });
//  router.post("/create",upload.single("file"),controller.create);
//  router.post("/list",controller.getList);
 
// module.exports=router;


//2



const router = require("express").Router();
const controller = require("../controllers/po_mapping.controllers");
const multer = require("multer");
const path = require("path");

const UPLOAD_DIR = 'Uploads/pomapping';
const ALLOWED_TYPES = ['.pdf', '.doc', '.docx', '.xls', '.xlsx'];

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, UPLOAD_DIR);
  },
  filename: (req, file, cb) => {
    const uniqueName = Date.now() + "-" + Math.round(Math.random() * 1e9) + path.extname(file.originalname);
    cb(null, uniqueName);
  }
});
const upload = multer({
  storage: storage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    if (ALLOWED_TYPES.includes(ext)) {
      cb(null, true);
    } else {
      cb(new Error('Invalid file type. Allowed: PDF, DOC, XLS'), false);
    }
  }
});

router.post("/create", upload.single("file"), controller.create);
// router.post("/update", upload.single("file"), controller.update);
router.get("/list", controller.getList);
router.get("/download/:id", controller.download);

module.exports = router;