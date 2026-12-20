#!/usr/bin/env python3
"""Split an audiobook (.m4b) into one audio file per chapter using ffmpeg.

Usage:
    python3 split_chapters.py book.m4b
    python3 split_chapters.py book.m4b -o chapters --ext m4a
"""

import argparse
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path


def parse_args():
    parser = argparse.ArgumentParser(description="Split an audiobook into chapter files.")
    parser.add_argument("input", type=Path, help="input file (e.g. book.m4b)")
    parser.add_argument("-o", "--output-dir", type=Path, default=Path("split"),
                        help="output directory (default: split)")
    parser.add_argument("-e", "--ext", default=None,
                        help="output file extension (default: same as input)")
    return parser.parse_args()


def get_chapters(path):
    """Return the list of chapters reported by ffprobe."""
    result = subprocess.run(
        ["ffprobe", "-v", "quiet", "-print_format", "json",
         "-show_chapters", str(path)],
        capture_output=True, text=True, check=True,
    )
    return json.loads(result.stdout).get("chapters", [])


def safe_name(title):
    """Strip characters that are invalid in filenames."""
    cleaned = re.sub(r'[/\\:*?"<>|]', "", title).strip().rstrip(".")
    return cleaned or "Untitled"


def extract_chapter(src, dest, start, end, title):
    cmd = [
        "ffmpeg", "-y", "-loglevel", "error",
        "-ss", start, "-to", end,   # input options: times refer to the source file
        "-i", str(src),
        "-map", "0:a",              # audio only (skips cover art streams)
        "-map_chapters", "-1",      # don't copy the full chapter list into each part
        "-metadata", f"title={title}",
        "-c", "copy",
        str(dest),
    ]
    subprocess.run(cmd, check=True)


def main():
    args = parse_args()

    for tool in ("ffmpeg", "ffprobe"):
        if not shutil.which(tool):
            sys.exit(f"Error: {tool} not found. Please install ffmpeg.")

    if not args.input.is_file():
        sys.exit(f"Error: file not found: {args.input}")

    try:
        chapters = get_chapters(args.input)
    except subprocess.CalledProcessError:
        sys.exit("Error: ffprobe could not read the file.")

    if not chapters:
        sys.exit("Error: no chapters found in this file.")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    ext = (args.ext or args.input.suffix or ".m4a").lstrip(".")
    width = max(2, len(str(len(chapters))))

    for i, ch in enumerate(chapters, 1):
        title = ch.get("tags", {}).get("title") or f"Chapter {i}"
        outfile = args.output_dir / f"{i:0{width}d} - {safe_name(title)}.{ext}"
        print(f"[{i}/{len(chapters)}] {outfile}")
        try:
            extract_chapter(args.input, outfile, ch["start_time"], ch["end_time"], title)
        except subprocess.CalledProcessError:
            sys.exit(f"Error: ffmpeg failed on chapter {i}.")

    print("Done.")


if __name__ == "__main__":
    main()

