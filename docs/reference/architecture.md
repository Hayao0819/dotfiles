# 構成

## ディレクトリ

| パス | 内容 |
|---|---|
| `flake.nix` / `flake.lock` | 出力の定義と依存バージョン |
| `nixos/` | NixOS のマシン別設定 |
| `home-manager/` | standalone Home Manager の設定 |
| `darwin/` | nix-darwin の設定 |
| `nix-on-droid/` | Android のユーザー環境 |
| `modules/` | 共通・プラットフォーム別のモジュール |
| `pkgs/` / `overlays/` | 独自パッケージとパッケージの変更 |
| `tasks.nix` | 更新・適用などの補助コマンド |

## 適用先

| 出力 | 対象 |
|---|---|
| `nixosConfigurations.XPS9350` | NixOS。Home Manager は `nixos/XPS9350/home.nix` を統合 |
| `nixosConfigurations.WSL` / `Installer` | NixOS-WSL / インストーラー |
| `homeConfigurations.xps9350-arch` | x86_64 Linux の XPS 9350。テーマ・XDG 設定を含み dconf 管理を無効化 |
| `homeConfigurations.debian` | x86_64 Linux。シェル・開発ツール中心 |
| `homeConfigurations.asahilinux` | aarch64 Linux。Debian 設定を継承し dconf 管理を無効化 |
| `homeConfigurations.wsl` | x86_64 Linux。壁紙・テーマ・音声設定を除外 |
| `darwinConfigurations.MacBook` | Apple Silicon の macOS |
| `nixOnDroidConfigurations.termux` | Android |

standalone の設定は `hayao` / `/home/hayao` 用です。
`home-manager/darwin/` は standalone 出力として登録されていません。
Asahi のカーネル・ブートローダー・音声基盤はホスト OS で管理します。

## 設定の追加

共通モジュールは `modules/` の各 `default.nix` から自動検出されます。
新しい Home Manager 設定は `home-manager/<名前>/default.nix` を作り、
`home-manager/default.nix` に対象アーキテクチャと出力を登録してください。
NixOS のマシンは `nixos/<名前>/configuration.nix` で定義します。

適用方法は [コマンド一覧](commands.md)、変更後の確認は [検証手順](../setup/validation.md) を参照してください。

## Claude Desktop

XPS9350 の `users.users.hayao.packages` に、既存の `llm-agents` 入力の `claude-desktop` を追加しています。
2026-11-25 時点の固定バージョンは 6.28899.6 です。新しい flake 入力は不要です。

[Anthropic の Linux ベータ版](https://code.claude.com/docs/en/desktop-linux)を
[`llm-agents.nix`](https://github.com/numtide/llm-agents.nix/tree/main/packages/claude-desktop)が再パッケージしています。
Linux パッケージは公式 APT リポジトリの `.deb` と同梱 Electron を利用し、FHS 環境で実行します。
アプリ一覧の `Claude`、または `claude-desktop` コマンドで起動できます。

システム適用前にユーザープロファイルへ一時導入した場合は、NixOS の適用後に
`nix profile remove claude-desktop` で一時導入分を削除し、二重管理を解消してください。
ブラウザー認証からアプリへ戻れない場合は、
`gio mime x-scheme-handler/claude com.anthropic.Claude.desktop` で関連付けます。

Cowork 用のファームウェアと virtiofsd はパッケージに含まれますが、QEMU はホストの PATH から利用します。
XPS9350 は既存の仮想化モジュールで QEMU を導入しています。
ログイン、MCP、Cowork の実動作はアプリ起動後に確認してください。
