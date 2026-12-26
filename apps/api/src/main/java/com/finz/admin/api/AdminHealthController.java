package com.finz.admin.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.finz.shared.api.ModuleHealthResponse;

@RestController
@RequestMapping("/api/admin")
public class AdminHealthController {

	@GetMapping("/health")
	public ModuleHealthResponse health() {
		return new ModuleHealthResponse("admin", "UP");
	}
}
