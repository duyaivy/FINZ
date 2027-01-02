package com.finz;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

class ModularityTests {

	@Test
	void verifiesModularStructure() {
		ApplicationModules.of(FinzApplication.class).verify();
	}

    @Test
    void exposesAccountManagementWithoutIdentityInternals() {
        var identity = ApplicationModules.of(FinzApplication.class).getModuleByName("identity").orElseThrow();
        var api = identity.getNamedInterfaces().getByName("account-management").orElseThrow();
        org.assertj.core.api.Assertions.assertThat(api.contains(com.finz.identity.api.AdminAccounts.class)).isTrue();
        org.assertj.core.api.Assertions.assertThat(api.contains(com.finz.identity.internal.AdminAccountService.class)).isFalse();
    }

    @Test
    void exposesOwnershipAsANarrowPublicModuleApi() {
        var identity = ApplicationModules.of(FinzApplication.class).getModuleByName("identity").orElseThrow();
        var api = identity.getNamedInterfaces().getByName("authorization").orElseThrow();
        org.assertj.core.api.Assertions.assertThat(api.contains(com.finz.identity.api.Ownership.class)).isTrue();
        org.assertj.core.api.Assertions.assertThat(api.contains(com.finz.identity.internal.IdentityService.class)).isFalse();
    }
}
