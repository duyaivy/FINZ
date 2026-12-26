package com.finz.catalog.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.finz.shared.api.ModuleHealthResponse;

@RestController
@RequestMapping("/api/catalog")
public class CatalogHealthController {

	@GetMapping("/health")
	public ModuleHealthResponse health() {
		return new ModuleHealthResponse("catalog", "UP");
	}
}
