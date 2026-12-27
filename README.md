# zephyr-hello

Zephyr RTOS の hello world。

west・Zephyr SDK・CMake・QEMU などのツールは Nix flake（[zephyr-nix](https://github.com/nix-community/zephyr-nix) など）で、Zephyr 本体とモジュールは west で取得する。

## 準備

[Nix](https://nixos.org/)（flakes 有効）と [direnv](https://direnv.net/)（nix-direnv 推奨）が必要。

```console
$ direnv allow
$ west update
```

Zephyr とモジュールは `.zephyr/` に入る。

`west init` は不要。`west init -l .` は親ディレクトリーに `.west/` を作ってしまうため、代わりに `.west/config` をリポジトリに含めている。

## ビルドと実行

```console
$ west build -b qemu_cortex_m3
$ west build -t run
```

QEMU は <kbd>Ctrl</kbd>+<kbd>a</kbd> <kbd>x</kbd> で終了する。

### Nix でビルドする

```console
$ nix build
```

`west update` なしでビルドでき、`result/zephyr.elf` ができる。Zephyr とモジュールは [west2nix](https://github.com/adisbladis/west2nix) で生成した `west2nix.toml` に従って Nix が取得する。ボードは `package.nix` の `board` で指定する。

## 他のボードを使う

`west.yaml` の `name-allowlist` にボードに対応する HAL（例: `hal_stm32`）を足して `west update` し、ボードを指定してビルドし直す。

```console
$ west build -p -b <board>
```

Arm Cortex-M / Cortex-R 以外のボードでは、`flake.nix` の `targets` に対応するツールチェーン（例: `riscv64-zephyr-elf`）も足す。

## Zephyr を更新する

次の 3 か所を同じバージョンに揃える。

- `west.yaml` の `revision`
- `flake.nix` の `zephyr.url`（Python パッケージの一覧を得るために使われる）
- `package.nix` の `BUILD_VERSION`（`nix build` での起動時のバージョン表示に使われる）

`west.yaml` を変えたら（モジュールの追加も含む）、`west2nix.toml` も作り直す。

```console
$ west update
$ west2nix
```

## フォーマットと検査

```console
$ nix fmt
```

git で追跡しているファイルだけが対象になる。

```console
$ nix flake check
```

フォーマット済みかどうかと、cspell によるスペルを検査する。正しい単語が指摘されたら `.cspell.yaml` の `words` に足す。

## ライセンス

[Apache License 2.0](LICENSE)
