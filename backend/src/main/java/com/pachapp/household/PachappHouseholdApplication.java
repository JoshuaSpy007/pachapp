package com.pachapp.household;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class PachappHouseholdApplication {

    public static void main(String[] args) {
        SpringApplication.run(PachappHouseholdApplication.class, args);
    }
}
