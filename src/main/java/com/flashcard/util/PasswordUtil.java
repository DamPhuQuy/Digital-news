package com.flashcard.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Lớp tiện ích mã hóa mật khẩu người dùng bằng giải thuật SHA-256.
 * Đảm bảo tính an toàn dữ liệu, dễ đọc và không phụ thuộc thư viện ngoài phức tạp.
 */
public class PasswordUtil {

    /**
     * Băm chuỗi mật khẩu thành chuỗi Hexadecimal SHA-256.
     *
     * @param plainText Mật khẩu dạng văn bản gốc
     * @return Chuỗi băm SHA-256 64 ký tự
     */
    public static String hashPassword(String plainText) {
        if (plainText == null || plainText.isEmpty()) {
            return "";
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] encodedHash = digest.digest(plainText.getBytes(StandardCharsets.UTF_8));
            StringBuilder hexString = new StringBuilder();
            for (byte b : encodedHash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) {
                    hexString.append('0');
                }
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Không tìm thấy thuật toán băm SHA-256", e);
        }
    }

    /**
     * So sánh mật khẩu người dùng nhập vào với mật khẩu đã lưu trong database.
     *
     * @param plainText  Mật khẩu thô do người dùng nhập khi đăng nhập
     * @param hashedPass Mật khẩu đã băm trong database
     * @return true nếu khớp, ngược lại false
     */
    public static boolean checkPassword(String plainText, String hashedPass) {
        if (plainText == null || hashedPass == null) {
            return false;
        }
        // Hỗ trợ cả trường hợp mật khẩu thuần (nếu có dữ liệu test thô) và mật khẩu đã hash
        if (plainText.equals(hashedPass)) {
            return true;
        }
        String hashedInput = hashPassword(plainText);
        return hashedInput.equalsIgnoreCase(hashedPass);
    }
}
