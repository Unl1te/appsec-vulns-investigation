package fr.christophetd.log4shell.vulnerableapp;

import java.util.regex.Pattern;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class MainController {

    private static final Logger logger = LogManager.getLogger(MainController.class);
    private static final Pattern API_VERSION_PATTERN = Pattern.compile("[A-Za-z0-9][A-Za-z0-9._-]{0,31}");

    @GetMapping("/")
    public ResponseEntity<String> index(
            @RequestHeader(value = "X-Api-Version", defaultValue = "1.0.0") String apiVersion) {
        if (apiVersion == null || !API_VERSION_PATTERN.matcher(apiVersion).matches()) {
            return ResponseEntity.badRequest().body("Invalid API version");
        }

        logger.info("Received a request for API version {}", apiVersion);
        return ResponseEntity.ok("Hello, world!");
    }
}
