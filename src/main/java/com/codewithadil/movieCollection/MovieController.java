package com.codewithadil.movieCollection;

import org.springframework.web.bind.annotation.*;

import org.springframework.hateoas.EntityModel;
import static org.springframework.hateoas.server.mvc.WebMvcLinkBuilder.*;
import java.util.List;

@RestController
public class MovieController {


    private final UserRepository userRepository;

    public MovieController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @GetMapping("/users")
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }

    @PostMapping
    public void createUser(@RequestBody User user) {
        userRepository.save(user);
    }

    @GetMapping("/users/{id}")
    public EntityModel<User> getUser(@PathVariable Long id) {
        User user = userRepository.findById(id).orElseThrow( () -> new UserNotFoundException(id));

        return EntityModel.of(user, linkTo(methodOn(MovieController.class).getUser(user.getId())).withSelfRel(),
                linkTo(methodOn(MovieController.class).getAllUsers()).withRel("allUsers"));
    }

    @PutMapping("/users/{id}")
    public User updateUser(@PathVariable Long id, @RequestBody User user) {
        return userRepository.findById(id).map(
                usr -> {
                    usr.setEmail(user.getEmail());
                    usr.setName(user.getName());
                    return userRepository.save(usr);
                })
                .orElseGet(() -> userRepository.save(user));
    }

    @DeleteMapping
    public void deleteUser(@PathVariable Long id) {
        userRepository.deleteById(id);
    }





}
