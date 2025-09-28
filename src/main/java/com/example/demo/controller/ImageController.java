package com.example.demo.controller;

import com.example.demo.service.ImageService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/images")
public class ImageController {

    private ImageService imageService = new ImageService();

    @GetMapping("/search")
    public ResponseEntity<String> searchImage(@RequestParam String query) {

        if (query == null) {
            return ResponseEntity.badRequest().body("Query parameter is required");
        }

        if (!imageService.isValidQuery(query)) {
            return ResponseEntity.badRequest().body("Query must be at least 3 characters long");
        }

        try {
            String imageUrl = imageService.fetchRandomImage(query);
            String formattedResponse = imageService.formatImageResponse(imageUrl, query);

            if (imageUrl.contains("placeholder")) {
                return ResponseEntity.status(404).body(formattedResponse);
            }

            return ResponseEntity.ok(formattedResponse);

        } catch (Exception e) {
            return ResponseEntity.status(500).body("Internal server error: " + e.getMessage());
        }
    }

    @GetMapping("/random")
    public ResponseEntity<String> getRandomImage() {
        try {
            String defaultQuery = "nature";
            String imageUrl = imageService.fetchRandomImage(defaultQuery);
            String formattedResponse = imageService.formatImageResponse(imageUrl, defaultQuery);

            if (imageUrl.contains("placeholder")) {
                return ResponseEntity.status(404).body(formattedResponse);
            }

            return ResponseEntity.ok(formattedResponse);
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Internal server error: " + e.getMessage());
        }
    }

    private boolean isEmptyOrNull(String str) {
        return str == null || str.trim().isEmpty();
    }

    @GetMapping("/health")
    public String health() {
        return "Image service is running";
    }
}