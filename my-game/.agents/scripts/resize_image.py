"""resize_image.py — 将图片裁切缩放到游戏所需的标准规格。

Usage:
    python resize_image.py <input> <output> <type>

Types:
    background  → 1920×1080 (16:9) — 中心裁切 + 缩放，适合场景背景
    portrait    → 512×512  (1:1)   — 中心裁切 + 缩放，适合角色肖像和物品图标
    icon        → 256×256  (1:1)   — 中心裁切 + 缩放，适合小图标

依赖: pip install Pillow
"""

import sys
from pathlib import Path
from typing import TYPE_CHECKING

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
if hasattr(sys.stderr, "reconfigure"):
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

if TYPE_CHECKING:
    from PIL import Image
else:
    Image = None

SPECS: dict[str, tuple[int, int]] = {
    "background": (1920, 1080),
    "portrait": (512, 512),
    "icon": (256, 256),
}


def center_crop_resize(img: "Image.Image", target_w: int, target_h: int) -> "Image.Image":
    """中心裁切到目标宽高比，再缩放到目标尺寸。"""
    src_w, src_h = img.size
    target_ratio: float = target_w / target_h
    src_ratio: float = src_w / src_h

    if src_ratio > target_ratio:
        new_w: int = int(src_h * target_ratio)
        left: int = (src_w - new_w) // 2
        img = img.crop((left, 0, left + new_w, src_h))
    elif src_ratio < target_ratio:
        new_h: int = int(src_w / target_ratio)
        top: int = (src_h - new_h) // 2
        img = img.crop((0, top, src_w, top + new_h))

    return img.resize((target_w, target_h), Image.LANCZOS)


def resize_image(input_path: str | Path, output_path: str | Path, img_type: str) -> None:
    """将单张图片后处理到目标规格。

    Args:
        input_path: 输入图片路径
        output_path: 输出图片路径
        img_type: 目标类型 ("background" / "portrait" / "icon")
    """
    image_mod = _require_pillow()
    input_path = Path(input_path)
    output_path = Path(output_path)

    if img_type not in SPECS:
        raise ValueError(f"未知类型 '{img_type}'，可用: {', '.join(SPECS.keys())}")

    if not input_path.exists():
        raise FileNotFoundError(f"输入文件不存在: {input_path}")

    target_w, target_h = SPECS[img_type]
    img: Image.Image = image_mod.open(input_path).convert("RGBA")
    src_w, src_h = img.size

    if src_w < target_w or src_h < target_h:
        print(f"⚠️ 源图 {src_w}×{src_h} 小于目标 {target_w}×{target_h}，拉伸会导致模糊")

    result: Image.Image = center_crop_resize(img, target_w, target_h)

    ext: str = output_path.suffix.lower()
    save_format: str = {".png": "PNG", ".jpg": "JPEG", ".jpeg": "JPEG", ".webp": "WEBP"}.get(ext, "PNG")
    if save_format == "JPEG":
        result = result.convert("RGB")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    result.save(str(output_path), save_format)
    print(f"✅ {img_type}: {input_path.name} → {output_path} ({target_w}×{target_h}, {save_format})")


def main() -> None:
    if len(sys.argv) != 4:
        print(__doc__)
        sys.exit(1)
    try:
        resize_image(sys.argv[1], sys.argv[2], sys.argv[3])
    except (ValueError, FileNotFoundError) as e:
        print(f"ERROR: {e}")
        sys.exit(1)


def _require_pillow():
    global Image
    if Image is not None:
        return Image
    try:
        from PIL import Image as _Image
    except ImportError as exc:
        print("ERROR: 需要 Pillow: pip install Pillow")
        raise SystemExit(1) from exc
    Image = _Image
    return Image


if __name__ == "__main__":
    main()
