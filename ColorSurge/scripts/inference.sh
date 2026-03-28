#!/bin/bash
# ColorSurge Mac MPS版运行脚本（支持自定义输入/输出）
# 使用方式：sh colorsurge_run.sh -i 输入视频路径 -o 输出视频路径 [-m 模型路径] [-t 模型类型]

# 默认参数（可根据需要修改）
DEFAULT_MODEL_PATH="./pretrain_models/colorsurge_tiny.pth"
DEFAULT_MODEL_TYPE="Tiny"
DEFAULT_OUTPUT="./results/color_video/colorized.mp4"

# 解析命令行参数
while getopts "i:o:m:t:" opt; do
  case $opt in
    i) INPUT_VIDEO="$OPTARG" ;;  # 输入视频路径（必传）
    o) OUTPUT_VIDEO="$OPTARG" ;; # 输出视频路径（可选）
    m) MODEL_PATH="$OPTARG" ;;   # 模型路径（可选）
    t) MODEL_TYPE="$OPTARG" ;;   # 模型类型（Tiny/Large，可选）
    \?) echo "无效参数: -$OPTARG" >&2; exit 1 ;;
    :) echo "参数 -$OPTARG 需要传入值" >&2; exit 1 ;;
  esac
done

# 校验必传参数
if [ -z "$INPUT_VIDEO" ]; then
  echo "❌ 错误：必须指定输入视频路径，使用 -i 参数"
  echo "✅ 使用示例：sh colorsurge_run.sh -i ./inputs/raw.mp4 -o ./outputs/color.mp4"
  exit 1
fi

# 补全可选参数（使用默认值）
MODEL_PATH=${MODEL_PATH:-$DEFAULT_MODEL_PATH}
MODEL_TYPE=${MODEL_TYPE:-$DEFAULT_MODEL_TYPE}
OUTPUT_VIDEO=${OUTPUT_VIDEO:-$DEFAULT_OUTPUT}

# 创建输出目录（避免权限不足）
OUTPUT_DIR=$(dirname "$OUTPUT_VIDEO")
mkdir -p "$OUTPUT_DIR"


# 打印运行信息
echo "========================================"
echo "🔧 ColorSurge Mac MPS 运行配置"
echo "📥 输入视频：$INPUT_VIDEO"
echo "📤 输出视频：$OUTPUT_VIDEO"
echo "🧠 模型路径：$MODEL_PATH"
echo "🔍 模型类型：$MODEL_TYPE"
echo "========================================"

# 运行ColorSurge推理（适配MPS）
python3 ./inference/video_colorization_pipeline_colorsurge.py \
    --input_video "$INPUT_VIDEO" \
    --model_path "$MODEL_PATH" \
    --output "$OUTPUT_VIDEO" \
    --model_type "$MODEL_TYPE" \

# 校验运行结果
if [ -f "$OUTPUT_VIDEO" ]; then
  echo "✅ 视频上色完成！输出路径：$OUTPUT_VIDEO"
else
  echo "❌ 视频上色失败，检查日志或输入视频格式"
  exit 1
fi
