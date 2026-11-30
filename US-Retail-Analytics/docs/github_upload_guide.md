# Putting the project on GitHub

## Option A: VS Code (no terminal)
1. Install Git from git-scm.com if you haven't. Restart VS Code.
2. File > Open Folder > pick the project folder.
3. Click the Source Control icon (left bar) > **Initialize Repository**.
4. Type a message such as `Initial commit: cleaning, SQL, EDA, RFM` in the box and click **Commit**. If it asks to stage all changes, say Yes.
5. Click **Publish Branch**. VS Code asks you to sign in to GitHub in the browser, then asks Public or Private. Pick **Public** for a portfolio project.
6. Open the repo link it gives you and check the files are there.

## Option B: GitHub website
1. github.com > New repository > name it `us-retail-analytics`, public, tick "Add a README" only if you plan to replace it. Create.
2. Add file > Upload files. Drag the contents of the project folder (not the zip). The web uploader allows files up to 25 MB, and a limit of 100 files per upload, so upload `data/`, `notebooks/`, `sql/` and so on in a few goes if needed.
3. Commit changes.

## Before you publish
- Add your Power BI screenshots to `powerbi/dashboard_screenshots/` and uncomment the image lines in the README.
- Read your own README out loud. Anything you can't explain, rewrite in your words or delete.
- The raw file is ~12 MB and contains other countries. It's fine to keep, or remove it and tell readers where to download it.
- Pin the repo on your GitHub profile and add the link to your resume.
