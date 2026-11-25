// Export every walked function of the current Ghidra program as C plus a TSV index.
// Usage: -postScript DumpFunctions <output-directory> [timeout-seconds]
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileOptions;
import ghidra.app.decompiler.DecompileResults;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;

import java.io.BufferedWriter;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.Locale;

public class DumpFunctions extends GhidraScript {
    private static String clean(String value) {
        if (value == null) return "";
        return value.replace('\t', ' ').replace('\r', ' ').replace('\n', ' ').trim();
    }

    private static String safeName(String value) {
        String cleaned = value.replaceAll("[^A-Za-z0-9_.-]", "_");
        if (cleaned.length() > 80) cleaned = cleaned.substring(0, 80);
        return cleaned.isEmpty() ? "unnamed" : cleaned;
    }

    private static void writeText(Path path, String text) throws Exception {
        Files.writeString(path, text, StandardCharsets.UTF_8,
            StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
    }

    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        if (args.length < 1 || args.length > 2) {
            throw new IllegalArgumentException("DumpFunctions <output-directory> [timeout-seconds]");
        }
        Path output = new File(args[0]).toPath().toAbsolutePath();
        int timeoutSeconds = args.length == 2 ? Integer.parseInt(args[1]) : 180;
        Path functionsDir = output.resolve("functions");
        Files.createDirectories(functionsDir);

        long started = System.nanoTime();
        int detected = currentProgram.getFunctionManager().getFunctionCount();
        int external = 0;
        FunctionIterator externalFunctions = currentProgram.getFunctionManager().getExternalFunctions();
        while (externalFunctions.hasNext()) {
            externalFunctions.next();
            external++;
        }
        int walked = 0;
        int exported = 0;
        int failed = 0;
        int noBody = 0;
        String sha256 = currentProgram.getExecutableSHA256();

        DecompInterface decompiler = new DecompInterface();
        DecompileOptions options = new DecompileOptions();
        decompiler.setOptions(options);
        decompiler.setSimplificationStyle("decompile");
        if (!decompiler.openProgram(currentProgram)) {
            throw new IllegalStateException("Decompiler refused the program: " + decompiler.getLastMessage());
        }

        try (BufferedWriter index = Files.newBufferedWriter(output.resolve("_FUNCTIONS.tsv"),
                StandardCharsets.UTF_8, StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING)) {
            index.write("entry\tname\tsize\tfunction_file\tstatus\terror\n");
            FunctionIterator functions = currentProgram.getFunctionManager().getFunctions(true);
            while (functions.hasNext() && !monitor.isCancelled()) {
                Function function = functions.next();
                walked++;
                String entry = String.format(Locale.ROOT, "0x%08x", function.getEntryPoint().getOffset());
                String name = function.getName();
                long size = function.getBody().getNumAddresses();
                String relative = "functions/" + entry + "_" + safeName(name) + ".c";
                String status = "exported";
                String error = "";

                if (size == 0) {
                    noBody++;
                    status = "no_body";
                    relative = "";
                }
                else {
                    try {
                        DecompileResults result = decompiler.decompileFunction(function, timeoutSeconds, monitor);
                        if (result.decompileCompleted() && result.getDecompiledFunction() != null) {
                            String header = "// Program: " + currentProgram.getName() + "\n" +
                                "// Program SHA-256: " + sha256 + "\n" +
                                "// Entry: " + entry + "\n// Name: " + name + "\n" +
                                "// Body addresses: " + size + "\n\n";
                            writeText(output.resolve(relative), header + result.getDecompiledFunction().getC());
                            exported++;
                        }
                        else {
                            failed++;
                            status = "failed";
                            error = clean(result.getErrorMessage());
                            if (error.isEmpty()) error = clean(decompiler.getLastMessage());
                            relative = "";
                        }
                    }
                    catch (Exception exception) {
                        failed++;
                        status = "failed";
                        error = clean(exception.toString());
                        relative = "";
                    }
                }
                index.write(entry + "\t" + clean(name) + "\t" + size + "\t" + relative + "\t" +
                    status + "\t" + error + "\n");
                if (walked % 100 == 0) {
                    index.flush();
                    println(String.format(Locale.ROOT,
                        "DumpFunctions %s: walked=%d exported=%d failed=%d no_body=%d",
                        currentProgram.getName(), walked, exported, failed, noBody));
                }
            }
            index.flush();
        }
        finally {
            decompiler.dispose();
        }

        double seconds = (System.nanoTime() - started) / 1_000_000_000.0;
        String summary = "program\t" + clean(currentProgram.getName()) + "\n" +
            "executable_path\t" + clean(currentProgram.getExecutablePath()) + "\n" +
            "sha256\t" + sha256 + "\n" +
            "detected\t" + detected + "\n" +
            "external\t" + external + "\n" +
            "walked\t" + walked + "\n" +
            "exported\t" + exported + "\n" +
            "failed\t" + failed + "\n" +
            "no_body\t" + noBody + "\n" +
            "cancelled\t" + monitor.isCancelled() + "\n" +
            String.format(Locale.ROOT, "seconds\t%.3f\n", seconds);
        writeText(output.resolve("_SUMMARY.tsv"), summary);
        println("DumpFunctions complete: " + output + " (" + exported + " exported, " + failed + " failed)");
    }
}
