package com.demo.onboarding;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class OnboardingController {

    @GetMapping("/onboarding/hello")
    public String hello() {
        return "Hello from onboarding service";
    }
}
