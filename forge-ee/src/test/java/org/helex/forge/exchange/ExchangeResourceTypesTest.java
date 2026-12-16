package org.helex.forge.exchange;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Set;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;

class ExchangeResourceTypesTest {

    /** Every generated model is listed, so a message Bundle can read every one of them back. */
    @Test
    void everyGeneratedModelIsAResourceType() throws IOException {
        Set<String> generated;
        try (Stream<Path> files = Files.walk(Path.of("src/main/java/org/helex/forge/exchange"))) {
            generated = files.filter(p -> p.toString().endsWith(".java"))
                    .filter(p -> read(p).contains("@Generated(\"forge-ig-gen\")"))
                    .map(p -> p.getFileName().toString().replace(".java", ""))
                    .collect(Collectors.toSet());
        }
        assertThat(generated).isNotEmpty();
        assertThat(new ExchangeResourceTypes().resourceTypes().keySet()).containsAll(generated);
    }

    private static String read(Path p) {
        try {
            return Files.readString(p);
        } catch (IOException e) {
            throw new IllegalStateException(e);
        }
    }
}
