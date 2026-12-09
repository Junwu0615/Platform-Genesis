# Session 001｜儲存庫盤點與交接

## 基線與發布

- 功能分支 `feat/engineering-evidence-showcase` 的基線為 `f8c07986c4f0f68aa5258c767cac4cb8f3647e8c`。Session 001 核對本機 HEAD、遠端 `main`、成功的 Pages deployment 及公開首頁。線上 HTML 與基線 HTML 的 SHA-256 一致。[基線提交](https://github.com/Junwu0615/Platform-Genesis/commit/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c) · [發布記錄](https://github.com/Junwu0615/Platform-Genesis/actions/runs/47641157877)
- 基線有 92 個追蹤檔案。工程報告在 `docs/`、架構圖與原始附件在 `assets/`。六份指定 PED 共 38 個儲存庫內附件連結存在。
- GitHub Actions 手動選擇 `main` 並檢查 `approved_sha`。腳本複製根 `assets/`、遞迴覆入 `site/` 並建立 `.nojekyll`。公開 Pages 管理設定 API 未提供設定值。[Workflow](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/.github/workflows/pages.yml) · [Build script](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/scripts/build-pages.sh)

## 原始網站

`site/index.html` 是英文單頁，含內嵌 CSS 和 JavaScript。五個導覽錨點為 `hero`、`projects`、`evolution`、`architecture`、`cli`。互動包括手機選單、主題、專案篩選、時間軸、CLI 和音訊。播放清單中的兩首 MP3 依 HTML 頁面相對路徑解析。GitHub 頭像、專案與社群 URL 為絕對路徑。`site/zh-TW/.gitkeep` 為佔位檔。 [原始 HTML](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/site/index.html)

## Session 002 交接

核准依序凍結 v1 原檔與四個相依資源、新增中文稽核及交接文件、建置 v2 英文與繁中靜態展示、切換根入口並保留舊 hash、執行工作樹與瀏覽器驗收。工程主張以[證據稽核](./engineering-evidence-audit.md)中的固定 PED 來源為準。Showcase 版本只標示展示，平台使用既有版本標識。

Session 001 執行唯讀盤點。Session 002 核准範圍為現有功能分支內的未提交實作及驗證。Git Commit、Push、Merge、Deployment 與 Pages 設定變更各自需要人工核准。
