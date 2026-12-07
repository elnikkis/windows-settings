# windows-settings

新しい Windows PC のセットアップ用。

## ソフトのインストール（winget）

`setup.ps1` に winget でインストールするソフトの一覧がある。管理者の PowerShell で実行する。

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

一覧は、インストールのしかたで3つに分けてある。

- `$machine`：システム全体にインストール（`--scope machine`）
- `$user`：ユーザー単位のインストーラーしかないもの（MSIX を含む）
- `$store`：Microsoft Store から

1行に「ID [winget install の追加オプション]」を書く。新しく追加するときは、どのインストーラーが選ばれるかを `winget show` で先に確認する（インストールはされない）。

```powershell
winget show --id Obsidian.Obsidian -e --scope machine
```

## 以前の版

Chocolatey を使っていた頃の内容は git の履歴に残っている。
