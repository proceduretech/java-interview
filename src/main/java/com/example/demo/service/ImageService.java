package com.example.demo.service;

import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;

@Service
public class ImageService {

    private static final String PICSUM_BASE_URL = "https://picsum.photos";
    private static final String BACKUP_API_URL = "https://source.unsplash.com";

    private final WebClient webClient = WebClient.builder()
            .baseUrl(PICSUM_BASE_URL)
            .build();

    public String fetchRandomImage(String query) {
        try {
            String seed = String.valueOf(query.hashCode());
            String url = "/800/600?random=" + seed;

            byte[] imageBytes = webClient.get()
                    .uri(url)
                    .retrieve()
                    .bodyToMono(byte[].class)
                    .block();

            if (imageBytes != null && imageBytes.length > 0) {
                return PICSUM_BASE_URL + url;
            }

            return BACKUP_API_URL + "/800x600/?" + query;

        } catch (Exception e) {
            System.out.println("Error fetching image: " + e.getMessage());

            try {
                return BACKUP_API_URL + "/800x600/?" + query;
            } catch (Exception e2) {
                return "https://via.placeholder.com/400x300?text=Error";
            }
        }
    }

    public boolean isValidQuery(String query) {
        return query != null && !query.trim().isEmpty() && query.length() > 2;
    }

    public String formatImageResponse(String imageUrl, String query) {
        return "{\n" +
               "  \"query\": \"" + query + "\",\n" +
               "  \"image_url\": \"" + imageUrl + "\",\n" +
               "  \"provider\": \"unsplash\",\n" +
               "  \"timestamp\": " + System.currentTimeMillis() + "\n" +
               "}";
    }
}