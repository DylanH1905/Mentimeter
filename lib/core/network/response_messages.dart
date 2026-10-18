class ResponseMessages {
  static const Map<String, String> vi = {
    'INVALID_CREDENTIALS': 'Email hoặc mật khẩu không chính xác.',
    'ACCOUNT_LOCKED': 'Tài khoản của bạn đã bị khóa.',
    'USER_NOT_FOUND': 'Không tìm thấy người dùng.',
    'EMAIL_ALREADY_EXISTS': 'Email đã tồn tại.',
    'UNAUTHORIZED': 'Vui lòng đăng nhập.',
    'FORBIDDEN': 'Bạn không có quyền thực hiện thao tác này.',
    'VALIDATION_ERROR': 'Dữ liệu không hợp lệ.',
    'INTERNAL_SERVER_ERROR': 'Đã xảy ra lỗi hệ thống.',
  };

  static String getMessage(
    String? code,
    String fallbackMessage,
  ) {
    if (code == null) return fallbackMessage;

    return vi[code] ?? fallbackMessage;
  }
}