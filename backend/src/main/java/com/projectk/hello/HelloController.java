package com.projectk.hello;

import io.micronaut.http.annotation.Controller;
import io.micronaut.http.annotation.Get;
import io.micronaut.http.annotation.QueryValue;
import io.micronaut.serde.annotation.Serdeable;

@Controller("/hello")
public class HelloController {

    @Get
    public Greeting hello(@QueryValue(defaultValue = "world") String name) {
        return new Greeting("Hello, " + name + "!");
    }

    @Serdeable
    public record Greeting(String message) {
    }
}
