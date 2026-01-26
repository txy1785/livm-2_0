package com.yct.livm;

// import org.apache.ibatis.annotations.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration;
import org.springframework.boot.autoconfigure.orm.jpa.HibernateJpaAutoConfiguration;

// @MapperScan("com.yct.livm.web.admin.mapper")
@SpringBootApplication(exclude = {
        HibernateJpaAutoConfiguration.class
})

public class LifeManagerApplication {

    public static void main(String[] args) {
        SpringApplication.run(LifeManagerApplication.class, args);
    }

}