Place the six button images for `component_align_distribute.form` in this folder.

Reserved names:

- left_align_vspace.png
- right_align_vspace.png
- center_align_vspace.png
- top_align_hspace.png
- bottom_align_hspace.png
- center_align_hspace.png

BMP copies with the same base names are generated and loaded by the form thumbnails.

Suggested image size: keep all six images the same size. The current imported images are 47x47 px.

The form now uses `THUMBNAIL` fields. Keep these field names unchanged:

- `Left_button`
- `Right_button`
- `CenterV_button`
- `Top_button`
- `Bottom_button`
- `CenterH_button`

The SKILL callback uses those names to choose the mode, and `CAD_bitmapAction` maps the thumbnail names to `.bmp` files.
