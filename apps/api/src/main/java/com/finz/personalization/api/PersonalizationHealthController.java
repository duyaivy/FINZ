package com.finz.personalization.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.finz.shared.api.ModuleHealthResponse;

@RestController
@RequestMapping("/api/personalization")
public class PersonalizationHealthController {

	@GetMapping("/health")
	public ModuleHealthResponse health() {
		return new ModuleHealthResponse("personalization", "UP");
	}
}
