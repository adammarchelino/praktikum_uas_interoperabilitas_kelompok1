export function success(res, data, message = 'Berhasil', status = 200) {
  return res.status(status).json({ success: true, message, data });
}

export function failure(res, message, status = 400, errors = undefined) {
  return res.status(status).json({
    success: false,
    message,
    ...(errors ? { errors } : {})
  });
}
