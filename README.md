# WQ42 Wikidata LLM based Assistant in OCI container

This repository contains configuration files for OCI containers to run [WQ42](https://gitlab.wikimedia.org/toolforge-repos/wq42) tool together with [llama.cpp](https://github.com/ggml-org/llama.cpp/) using any compatible language model.

## How to run

```bash
$ MODEL_FILE=/home/user/model.gguf docker compose up -d
```

Go to `http://localhost:8000` in your favourite browser.

## How to stop

Just stopping:

```bash
$ MODEL_FILE=/home/user/model.gguf docker compose stop
```

Stopping and removal:

```bash
$ MODEL_FILE=/home/user/model.gguf docker compose down
```

## Which language model to use?

This tool can run even on your laptop. If you have enough RAM and skill.

Firstly, the model must be in GGUF format.

Then it must support usage of tools. This information is usually provided on its model card.

Depending on how much RAM you have, you should pick GGUF file that fits in your available RAM together with the containers and their content. I usually use files with quantization marked as "Q4_K_M".

### Successfully tested with

* Gemma 4 (26B A4B, E4B)
* GPT OSS (20B)
* Qwen 3 (14B)
* Qwen 3.5 (9B)

## License

Both WQ42 and llama.cpp are under the MIT license.

This repository contains the OCI container files and other configuration files only. It is under the 0BSD license.
