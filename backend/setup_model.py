"""Prepare the upstream RT-DETRv4 code and BlueSentinel model configs."""

import shutil
import subprocess
from pathlib import Path

from huggingface_hub import hf_hub_download


BACKEND_DIR = Path(__file__).parent.resolve()
REPO_DIR = BACKEND_DIR / "RT-DETRv4"
ARCH_REPO_URL = "https://github.com/AIMIA-PKU/RT-DETRv4.git"
SPACE_REPO = "coding-droid-123/BlueSentinel"
SPACE_REVISION = "d80194a575d2ca391170502da1b8bc8489faa041"

CONFIG_FILES = {
    "dfine_hgnetv2_l_trashcan.yml": Path("configs/dfine/dfine_hgnetv2_l_trashcan.yml"),
    "trashcan_detection.yml": Path("configs/dataset/trashcan_detection.yml"),
}


def patch_device_bug() -> None:
    path = REPO_DIR / "engine" / "rtv4" / "hybrid_encoder.py"
    text = path.read_text(encoding="utf-8")
    original = "                    pos_embed = getattr(self, f'pos_embed{enc_ind}', None)"
    replacement = (
        original
        + "\n"
        + "                    if pos_embed is not None:\n"
        + "                        pos_embed = pos_embed.to(src_flatten.device)"
    )
    if "pos_embed.to(src_flatten.device)" in text:
        return
    if original not in text:
        raise RuntimeError(f"Expected hybrid encoder device line not found: {path}")
    path.write_text(text.replace(original, replacement, 1), encoding="utf-8")


def main() -> None:
    if not (REPO_DIR / "engine" / "core" / "yaml_config.py").is_file():
        if REPO_DIR.exists():
            raise RuntimeError(
                f"RT-DETRv4 directory exists but is incomplete: {REPO_DIR}. "
                "Move it aside before running setup again."
            )
        subprocess.run(["git", "clone", "--depth", "1", ARCH_REPO_URL, str(REPO_DIR)], check=True)

    for filename, relative_path in CONFIG_FILES.items():
        downloaded = hf_hub_download(
            repo_id=SPACE_REPO,
            repo_type="space",
            revision=SPACE_REVISION,
            filename=filename,
        )
        destination = REPO_DIR / relative_path
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(downloaded, destination)
        print(f"Installed model config: {destination}")

    patch_device_bug()
    print(f"Model architecture is ready at {REPO_DIR}")


if __name__ == "__main__":
    main()
