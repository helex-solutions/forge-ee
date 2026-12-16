package org.helex.forge.ee;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Resource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.node.ObjectNode;

/**
 * Test helper for the Estonian IG example JSON under {@code src/test/resources/fixtures/}: the wire
 * half of {@code forge-core}'s test {@code Fixtures}, which is not on this module's test classpath.
 *
 * <p>The files under {@code fixtures/ee-mpi/} are examples of the Estonian MPI implementation guide
 * (as published around {@code ee.fhir.mpi} 1.5.0; text and contained resources differ from the
 * package): narrative, {@code contained} resources and day-only {@code dateTime}s included. {@link
 * #assertWireRoundTrip} reads one with {@code ForgeMapper.readResource} and compares what {@code
 * ForgeMapper.writeResource} writes back with the whole fixture — the <em>wire</em> form.
 *
 * <p>Every element in the example must survive read → write untouched. Where Forge does not model an
 * element, {@link #assertWireRoundTrip} takes its path <em>by name</em>; there is no way to ignore
 * unknown content wholesale, and a path that matches nothing fails the test, so the list cannot go
 * stale.
 */
final class EeFixtures {

    private EeFixtures() {}

    public static String read(String name) {
        try (InputStream in = EeFixtures.class.getResourceAsStream("/fixtures/" + name)) {
            if (in == null) {
                throw new IllegalArgumentException("no fixture " + name);
            }
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /**
     * Read the fixture by its {@code resourceType}, write it in wire form, read that again, and
     * assert that (a) the second write is byte-identical to the first, (b) {@code resourceType} is
     * the first element written and (c) the written JSON equals the fixture minus {@code
     * unmodelled}. Returns the re-read resource for typed assertions.
     *
     * @param unmodelled the elements of this fixture Forge has no field for, as dotted paths from
     *     the root ({@code communication}, {@code entry.resource.communication}); a path through an
     *     array applies to each of its items. Each must be present in the fixture.
     */
    public static Resource assertWireRoundTrip(String name, String... unmodelled) {
        return assertWireRoundTripOf(name, read(name), unmodelled);
    }

    /** {@link #assertWireRoundTrip} for JSON the test assembled itself; {@code name} labels the failures. */
    public static Resource assertWireRoundTripOf(String name, String source, String... unmodelled) {
        Resource first = ForgeMapper.readResource(source);
        String json = ForgeMapper.writeResource(first);
        Resource second = ForgeMapper.readResource(json);
        assertThat(ForgeMapper.writeResource(second))
                .as("write→read→write of %s is stable", name)
                .isEqualTo(json);
        assertThat(json).as("%s is written with resourceType first", name).startsWith("{\"resourceType\":\"");

        JsonNode expected = tree(source);
        for (String path : unmodelled) {
            assertThat(remove(expected, path.split("\\."), 0))
                    .as("unmodelled element %s is present in %s", path, name)
                    .isPositive();
        }
        assertThat(tree(json)).as("Forge writes back every element of %s", name).isEqualTo(expected);
        return second;
    }

    /** Removes the element at {@code path} below {@code node}; returns how many were removed. */
    private static int remove(JsonNode node, String[] path, int at) {
        if (node.isArray()) {
            int removed = 0;
            for (JsonNode item : node) {
                removed += remove(item, path, at);
            }
            return removed;
        }
        if (!node.isObject() || !node.has(path[at])) {
            return 0;
        }
        if (at == path.length - 1) {
            ((ObjectNode) node).remove(path[at]);
            return 1;
        }
        return remove(node.get(path[at]), path, at + 1);
    }

    public static JsonNode tree(String json) {
        return ForgeMapper.instance().readTree(json);
    }
}
