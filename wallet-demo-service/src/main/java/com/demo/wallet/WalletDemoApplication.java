package com.demo.wallet;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.web.client.RestTemplate;

@SpringBootApplication
public class WalletDemoApplication {

    public static void main(String[] args) {
        SpringApplication.run(WalletDemoApplication.class, args);
    }  
}
