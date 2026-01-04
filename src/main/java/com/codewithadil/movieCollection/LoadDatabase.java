package com.codewithadil.movieCollection;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class LoadDatabase {

    @Bean
    CommandLineRunner initDatabase(UserRepository userRepository) {
        return args -> {
            userRepository.save(new User("adil", "adilsyts@hotmail.co.uk"));
            userRepository.save(new User("amela", "kurtovic@btinternet.com"));
        };
    }
}
