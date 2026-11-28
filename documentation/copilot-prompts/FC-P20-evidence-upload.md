# FC-P20 — Evidence upload
Priority: P1 | Screen: Evidence upload | Depends on: FC-P03

## Prompt

[FC-P20] Evidence upload
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Photo evidence capture and upload widget for field agents.

PACKAGE: image_picker (read and confirm licence before adding)

EVIDENCEUPLOADER WIDGET:
- Camera button: open device camera
- Gallery button: open photo gallery
- Thumbnail preview of selected image
- File name and file size display
- ProgressRingPainter (CustomPainter): determinate progress ring showing real upload progress (never fake/indeterminate)
- Retry button on failure
- Offline pending state: queue upload for when connectivity returns

CONSTRAINTS:
- Accepted formats: JPG and PNG only
- Maximum file size: 5 MB after on-device compression

ANIMATIONS:
- Thumbnail fades in over 200ms when selected

TESTS REQUIRED:
- File type validation rejects non JPG/PNG
- Size limit enforced (>5MB rejected)
- Progress ring states: 0%, 50%, 100%
- Offline pending state renders correctly
- Semantics: progress value announced correctly

DEPENDS ON: FC-P03
