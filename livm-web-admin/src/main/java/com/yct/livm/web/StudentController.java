package com.yct.livm.web;

import com.yct.livm.common.model.pojo.Student;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 10:47
 * @Description:
 */
@RestController
@RequestMapping("/api/admin/student")
public class StudentController {

    @GetMapping
    public Student getStudent() {
        Student student = new Student();
        student.setAge(18);
        student.setName("yct");
        return student;
    }
}
