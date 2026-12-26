package com.finz.shared.api;

import java.util.List;
import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class ApiHealthController {

	@GetMapping("/health")
	public Map<String, Object> health() {
		return Map.of(
				"service", "finz-api",
				"status", "UP",
				"architecture", "modular-monolith",
				"modules", List.of(
						"identity",
						"catalog",
						"learning",
						"personalization",
						"simulation",
						"admin"
				)
		);
	}
}
