export function allowRoles(...roles) {
  return (req, res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({ success: false, message: 'Kamu tidak memiliki hak akses untuk fitur ini.' });
    }
    next();
  };
}

export function requireStudent(req, res, next) {
  // Sesuai aturan Laravel: pengurus UKM bukan mahasiswa murni untuk pendaftaran.
  if (!req.user || req.user.role !== 'mahasiswa' || req.user.jabatan_ukm) {
    return res.status(403).json({ success: false, message: 'Fitur ini hanya tersedia untuk mahasiswa.' });
  }
  next();
}
