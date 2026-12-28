# Publishing a new version

These steps use [GitHub Desktop](https://desktop.github.com), so no commands are needed.

## Once, to set up

1. Install GitHub Desktop and sign in with your GitHub account.
2. Choose **File > Clone repository**, pick `VitRegex` and choose a folder. That folder is now your working copy.
3. Make your changes to the files in that folder from now on. The files in the older zips have the long comment headers and the text manual, so copying them in would undo the clean-up.

## For each version

1. Change the files in the folder. Keep the file names the same from version to version.
   - Update the version number near the top of `VitRegex.clw`, `VitRegex.inc` and `VitRegex debug version with tracing.clw`.
   - Add the release notes at the top of `CHANGELOG.md`, under a new `## Version ...` heading. A separate `CHANGES-1.xx.md` file is no longer needed.
   - Update the manual pages in `docs/manual` if something changed.
2. In GitHub Desktop, look over the changes, type a short summary such as `VitRegex 1.23`, then click **Commit to main** and **Push origin**.
3. On the GitHub page of the repository, open **Releases** and click **Draft a new release**.
   - **Tag**: type the new one, such as `v1.23`, and choose **Create new tag on publish**.
   - **Title**: for example `VitRegex 1.23 (15 January 2027)`.
   - **Notes**: paste the release notes from `CHANGELOG.md`.
   - Drag in a zip of the files if you want one to download by name. GitHub also adds its own "Source code" zip to every release.
   - Leave **Set as the latest release** ticked, or tick **Set as a pre-release** for a beta.
4. Click **Publish release**.

## Good to know

- Nothing is lost by a commit. Every earlier version stays in the history and under its tag.
- A link that always leads to the newest version is the address of the repository with `/releases/latest` on the end.
- The source files have Windows (CRLF) line ends, which Clarion needs. GitHub Desktop takes care of that. Uploading source files through the web page does not, so use GitHub Desktop for those.
