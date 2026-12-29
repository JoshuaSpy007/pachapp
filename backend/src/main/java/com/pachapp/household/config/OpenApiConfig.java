package com.pachapp.household.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI pachappOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("PachApp Household Module API")
                        .version("1.0.0")
                        .description("REST API for the PachApp Household mobile app and inter-module integration (Worker, Admin/Local Body, Partner Store/KSEB, and AI Scale/Plastic Detection modules)."))
                .components(new Components()
                        .addSecuritySchemes("BearerAuth",
                                new SecurityScheme()
                                        .type(SecurityScheme.Type.HTTP)
                                        .scheme("bearer")
                                        .bearerFormat("JWT")
                                        .description("JWT token returned by /api/v1/auth/login or /api/v1/auth/register"))
                        .addSecuritySchemes("IntegrationApiKey",
                                new SecurityScheme()
                                        .type(SecurityScheme.Type.APIKEY)
                                        .in(SecurityScheme.In.HEADER)
                                        .name("X-API-Key")
                                        .description("Service-to-service API key for /api/v1/integration/** endpoints")));
    }
}
