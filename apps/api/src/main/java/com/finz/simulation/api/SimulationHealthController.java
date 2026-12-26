package com.finz.simulation.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.finz.shared.api.ModuleHealthResponse;

@RestController
@RequestMapping("/api/simulation")
public class SimulationHealthController {

	@GetMapping("/health")
	public ModuleHealthResponse health() {
		return new ModuleHealthResponse("simulation", "UP");
	}
}
