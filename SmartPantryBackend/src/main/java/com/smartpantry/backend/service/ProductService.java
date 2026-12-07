package com.smartpantry.backend.service;

import com.smartpantry.backend.model.FoodProduct;
import com.smartpantry.backend.repository.FoodProductRepository;

import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.client.JdkClientHttpRequestFactory;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.Map;

@Service
public class ProductService {

    private final FoodProductRepository repository;
    private final RestClient restClient;

    public ProductService(FoodProductRepository repository) {

        this.repository = repository;

        HttpClient client = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();

        JdkClientHttpRequestFactory factory =
            new JdkClientHttpRequestFactory(client);

        factory.setReadTimeout(Duration.ofSeconds(10));

        this.restClient = RestClient.builder()
            .baseUrl("https://world.openfoodfacts.org")
            .requestFactory(factory)
            .defaultHeader(
                "User-Agent",
                "SmartPantry/1.0 (scottcoleman1223@gmail.com)"
            )
            .build();
    }

    public FoodProduct findProduct(String barcode) {

        if (!barcode.matches("[0-9]{8,14}")) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Invalid barcode"
            );
        }

        return repository.findByBarcode(barcode)
            .orElseGet(() -> fetchProduct(barcode));
    }

    private FoodProduct fetchProduct(String barcode) {

        Map<?, ?> response;

        try {
            response = restClient.get()
                .uri(
                    "/api/v2/product/{barcode}.json"
                    + "?fields=product_name,categories",
                    barcode
                )
                .retrieve()
                .body(Map.class);

        } catch (HttpClientErrorException.NotFound ex) {

            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Product not found"
            );

        } catch (RestClientException ex) {

            throw new ResponseStatusException(
                HttpStatus.BAD_GATEWAY,
                "Open Food Facts is unavailable"
            );
        }

        if (response == null ||
            !"1".equals(String.valueOf(response.get("status"))) ||
            !(response.get("product") instanceof Map<?, ?> product)) {

            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Product not found"
            );
        }

        String productName = getText(
            product.get("product_name"),
            "Unknown Product"
        );

        String category = getText(
            product.get("categories"),
            "Uncategorized"
        );

        category = category.split(",")[0].trim();

        productName = truncate(productName, 255);
        category = truncate(category, 50);

        try {
            return repository.save(
                barcode,
                productName,
                category
            );

        } catch (DuplicateKeyException ex) {

            return repository.findByBarcode(barcode)
                .orElseThrow(() -> ex);
        }
    }

    private String getText(Object value, String fallback) {

        if (value instanceof String text &&
            !text.isBlank()) {

            return text.trim();
        }

        return fallback;
    }

    private String truncate(String value, int maxLength) {

        return value.length() > maxLength
            ? value.substring(0, maxLength)
            : value;
    }
}
