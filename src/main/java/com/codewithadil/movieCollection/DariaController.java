package com.codewithadil.movieCollection;


import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class DariaController {

    @GetMapping("/daria")
    public String getDariaMSG() {
        return "Love you my princess.\nCan't wait to freeze in norway with you.";
    }
}
