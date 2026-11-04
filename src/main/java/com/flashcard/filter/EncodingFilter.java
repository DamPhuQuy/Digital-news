package com.flashcard.filter;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import java.io.IOException;

/**
 * Filter thiết lập bảng mã UTF-8 cho toàn bộ request và response trong hệ thống.
 * Đảm bảo hiển thị chuẩn xác tiếng Việt có dấu và các ký tự phiên âm quốc tế IPA (/ˌpɜːsɪˈvɪə/).
 * Tuyệt đối bỏ qua các tài nguyên tĩnh (/static/*) để không can thiệp MIME-type của CSS và JS.
 */
@WebFilter(filterName = "EncodingFilter", urlPatterns = {"/*"})
public class EncodingFilter implements Filter {

    private static final String ENCODING = "UTF-8";

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        // Thiết lập mã hóa request UTF-8 để nhận dữ liệu tiếng Việt từ form
        request.setCharacterEncoding(ENCODING);

        if (request instanceof HttpServletRequest) {
            HttpServletRequest req = (HttpServletRequest) request;
            String servletPath = req.getServletPath();
            String uri = req.getRequestURI();

            // Bỏ qua tài nguyên tĩnh: CSS, JS, ảnh, fonts - để container phục vụ nguyên bản
            if ((servletPath != null && servletPath.startsWith("/static/"))
                    || (uri != null && uri.contains("/static/"))
                    || (uri != null && (uri.endsWith(".css") || uri.endsWith(".js") || uri.endsWith(".png") || uri.endsWith(".ico")))) {
                chain.doFilter(request, response);
                return;
            }

            // Với các trang JSP động, thiết lập encoding và content type tiếng Việt
            response.setCharacterEncoding(ENCODING);
            response.setContentType("text/html; charset=UTF-8");
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
