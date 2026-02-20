# SuperNotch Developer Quickstart

## Project Structure

- `App/`: macOS menu bar app and notch panel shell.
- `Packages/SNAssistant`: command routing and fallback behavior.
- `Packages/SNAIProviders`: provider abstraction + OpenAI provider.
- `Packages/SNPluginContracts`: plugin manifest schema and loader.
- `Packages/SNPluginHost`: out-of-process plugin process host and lifecycle manager.
- `Plugins/EchoWorkflow`: sample plugin executable.

## Running Tests

```bash
swift test
```

## Plugin Manifest Location

Installed plugins are discovered from:

`~/Library/Application Support/SuperNotch/Plugins/<plugin-id>/manifest.json`

## Sample Plugin Setup

Copy the sample plugin folder to the plugin root and ensure the `entryPoint` binary is executable.
