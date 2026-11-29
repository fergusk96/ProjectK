package com.projectk.hello;

import io.micronaut.http.client.HttpClient;
import io.micronaut.http.client.annotation.Client;
import io.micronaut.test.extensions.junit5.annotation.MicronautTest;
import jakarta.inject.Inject;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

@MicronautTest
class HelloControllerTest {

    @Inject
    @Client("/")
    HttpClient client;

    @Test
    void greetsTheWorldByDefault() {
        var greeting = client.toBlocking().retrieve("/hello", HelloController.Greeting.class);
        assertEquals("Hello, world!", greeting.message());
    }

    @Test
    void greetsByName() {
        var greeting = client.toBlocking().retrieve("/hello?name=Ada", HelloController.Greeting.class);
        assertEquals("Hello, Ada!", greeting.message());
    }
}
