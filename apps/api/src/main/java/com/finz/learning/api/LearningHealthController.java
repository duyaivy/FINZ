package com.finz.learning.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.finz.shared.api.ModuleHealthResponse;

@RestController
@RequestMapping("/api/learning")
public class LearningHealthController {

	@GetMapping("/health")
	public ModuleHealthResponse health() {
		return new ModuleHealthResponse("learning", "UP");
	}
}
