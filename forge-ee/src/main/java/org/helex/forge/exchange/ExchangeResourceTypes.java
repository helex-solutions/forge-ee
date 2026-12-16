package org.helex.forge.exchange;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import org.helex.forge.jackson.ResourceTypeProvider;
import org.helex.forge.resource.Resource;
import org.helex.forge.validation.TypeForged;

/**
 * Names this jar's {@link ExchangeResource} models for forge-core's Jackson module, so a message
 * {@code Bundle} reads an entry back into its class by {@code resourceType}.
 *
 * <p>No list kept by hand: the models are the classes the conformance index of each layer names.
 * Each entry of {@code index.txt} is a StructureDefinition file; the class is found by the
 * {@code @TypeForged} url its generated Java carries, and its {@code resourceType} is its simple
 * name — the model's {@code name} in the IG.
 */
public final class ExchangeResourceTypes implements ResourceTypeProvider {

    static final String[] CLASSES = {"org/helex/forge/exchange/model-classes.txt"};

    @Override
    public Map<String, Class<? extends Resource>> resourceTypes() {
        Map<String, Class<? extends Resource>> out = new LinkedHashMap<>();
        for (String list : CLASSES) {
            try (InputStream in = ExchangeResourceTypes.class.getClassLoader().getResourceAsStream(list)) {
                if (in == null) {
                    continue;
                }
                BufferedReader r = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8));
                for (String line; (line = r.readLine()) != null; ) {
                    String name = line.strip();
                    if (name.isEmpty() || name.startsWith("#")) {
                        continue;
                    }
                    Class<?> type = Class.forName(name, false, ExchangeResourceTypes.class.getClassLoader());
                    if (!ExchangeResource.class.isAssignableFrom(type) || !type.isAnnotationPresent(TypeForged.class)) {
                        throw new IllegalStateException(name + " is listed as an exchange model but is not one");
                    }
                    out.put(type.getSimpleName(), type.asSubclass(Resource.class));
                }
            } catch (IOException e) {
                throw new UncheckedIOException(e);
            } catch (ClassNotFoundException e) {
                throw new IllegalStateException("exchange model class missing: " + e.getMessage(), e);
            }
        }
        return out;
    }
}
