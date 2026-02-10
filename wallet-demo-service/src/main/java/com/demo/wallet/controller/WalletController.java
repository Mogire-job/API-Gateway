package com.demo.wallet.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;

@RestController
public class WalletController {

    private final RestTemplate restTemplate;

    // Inject the Onboarding service URL from application.properties
    @Value("${onboarding.service.url}")
    private String onboardingServiceUrl;

    public WalletController(RestTemplate restTemplate) {
        this.restTemplate = restTemplate;
    }

    // Call Onboarding service via API Gateway
    @GetMapping("/wallet/call-onboarding")
    public String callOnboarding() {
        String endpoint = onboardingServiceUrl + "/hello"; // Gateway route already includes /api/onboarding
        try {
            return restTemplate.getForObject(endpoint, String.class);
        } catch (RestClientException e) {
            return "Failed to call Onboarding service: " + e.getMessage();
        }
    }

    @GetMapping("/wallet/hello")
    public String hello() {
        return "Hello from Wallet Demo Service!";
    }
}
