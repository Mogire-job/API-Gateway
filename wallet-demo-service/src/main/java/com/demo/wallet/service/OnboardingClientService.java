package com.demo.wallet.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Service
public class OnboardingClientService {

    @Autowired
    private RestTemplate restTemplate;

    // Call onboarding service endpoint
    public String callOnboardingHello() {
        String url = "http://localhost:8081/onboarding/hello"; // Onboarding endpoint
        return restTemplate.getForObject(url, String.class);
    }
}
