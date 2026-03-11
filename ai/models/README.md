# Model Specifications

Place Azure ML model registration YAML files here.

Each file defines a model to be registered in the AI Foundry workspace during deployment.

## Format

```yaml
# my-model.yml
$schema: https://azuremlschemas.azureedge.net/latest/model.schema.json
name: my-model
version: 1
path: ./model-files/          # or a HuggingFace Hub path
description: "My model description"
type: mlflow_model             # mlflow_model | triton_model | custom_model
```

## Security requirements

- Only `.safetensors`, `.onnx`, or `.gguf` formats are approved
- Do NOT commit `.pkl`, `.pt`, or `.pth` files — these will be blocked by the pipeline
- Register SHA256 checksums in `ai/policies/model-allowlist.yml` before deploying to prod
- Model source must be from an org in `approved_organizations` or listed in `approved_models`
