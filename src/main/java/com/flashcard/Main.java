package com.flashcard;

import org.apache.catalina.WebResourceRoot;
import org.apache.catalina.core.StandardContext;
import org.apache.catalina.startup.Tomcat;
import org.apache.catalina.webresources.DirResourceSet;
import org.apache.catalina.webresources.StandardRoot;

import java.io.File;

/**
 * Lớp khởi chạy hệ thống nhanh chóng bằng Embedded Tomcat tích hợp.
 * Giúp giảng viên và các thành viên trong nhóm có thể chạy trực tiếp ứng dụng
 * chỉ với lệnh 'mvn exec:java' hoặc nhấn Run trong IDE (Eclipse/IntelliJ/NetBeans)
 * mà không cần cài đặt hay cấu hình máy chủ Tomcat rời phức tạp.
 */
public class Main {

    public static void main(String[] args) throws Exception {
        int port = 8088; // Cổng chạy web (tránh trùng với 8080 nếu đang có dịch vụ khác)
        String portEnv = System.getenv("PORT");
        if (portEnv != null) {
            try {
                port = Integer.parseInt(portEnv);
            } catch (NumberFormatException ignored) {}
        }

        Tomcat tomcat = new Tomcat();
        tomcat.setPort(port);
        tomcat.getConnector(); // Khởi tạo connector mặc định

        String webappDirLocation = "src/main/webapp";
        File webappDir = new File(webappDirLocation);
        if (!webappDir.exists()) {
            webappDir = new File("Flash-Card-English/src/main/webapp");
        }

        StandardContext ctx = (StandardContext) tomcat.addWebapp("", webappDir.getAbsolutePath());
        ctx.setParentClassLoader(Main.class.getClassLoader());
        ctx.setReloadable(true);

        // Nạp các lớp đã biên dịch vào Webapp ClassLoader
        File additionWebInfClasses = new File("target/classes");
        if (additionWebInfClasses.exists()) {
            WebResourceRoot resources = new StandardRoot(ctx);
            resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/classes",
                    additionWebInfClasses.getAbsolutePath(), "/"));
            ctx.setResources(resources);
        }

        System.out.println("==================================================================");
        System.out.println("  FLASHCARD ENGLISH LEARNING WEB APPLICATION (JSP/SERVLET MVC)   ");
        System.out.println("==================================================================");
        System.out.println("  Đang khởi động máy chủ tại: http://localhost:" + port);
        System.out.println("  Nhấn Ctrl + C để dừng máy chủ.");
        System.out.println("==================================================================");

        tomcat.start();
        tomcat.getServer().await();
    }
}
