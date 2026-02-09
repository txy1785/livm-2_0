package com.yct.livm;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.orm.jpa.HibernateJpaAutoConfiguration;
import org.springframework.scheduling.annotation.EnableScheduling;

// @MapperScan("com.yct.livm.web.admin.mapper")
@SpringBootApplication(exclude = {
        HibernateJpaAutoConfiguration.class
})
@EnableScheduling
public class LifeManagerApplication {

    public static void main(String[] args) {
        SpringApplication.run(LifeManagerApplication.class, args);
    }

}