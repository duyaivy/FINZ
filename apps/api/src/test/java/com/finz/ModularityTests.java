package com.finz;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

class ModularityTests {

	@Test
	void verifiesModularStructure() {
		ApplicationModules.of(FinzApplication.class).verify();
	}

    @Test
    void exposesOwnershipAsANarrowPublicModuleApi() {
        var identity = ApplicationModules.of(FinzApplication.class).getModuleByName("identity").orElseThrow();
        var api = identity.getNamedInterfaces().getByName("authorization").orElseThrow();
        org.assertj.core.api.Assertions.assertThat(api.contains(com.finz.identity.api.Ownership.class)).isTrue();
        org.assertj.core.api.Assertions.assertThat(api.contains(com.finz.identity.internal.IdentityService.class)).isFalse();
    }
}
