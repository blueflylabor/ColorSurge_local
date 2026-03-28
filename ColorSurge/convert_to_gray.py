import cv2
import os
import argparse

def video_to_gray(video_path, output_path, fps=None):
    """
    将彩色视频转换为黑白视频（适配ColorSurge）
    :param video_path: 输入视频路径
    :param output_path: 输出黑白视频路径
    :param fps: 输出视频帧率（默认使用原视频帧率）
    """
    # 创建输出目录（若不存在）
    output_dir = os.path.dirname(output_path)
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
    
    # 读取输入视频
    cap = cv2.VideoCapture(video_path)
    if not cap.isOpened():
        raise ValueError(f"无法打开视频文件：{video_path}")
    
    # 获取视频参数
    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
    original_fps = cap.get(cv2.CAP_PROP_FPS) if fps is None else fps
    fourcc = cv2.VideoWriter_fourcc(*'avc1')  # H.264编码，OpenCV/ColorSurge兼容
    total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
    
    # 校验帧数（满足ColorSurge≥16帧要求）
    if total_frames < 16:
        print(f"⚠️ 原视频仅{total_frames}帧，自动补帧到16帧以适配ColorSurge")
        total_frames = 16
    
    # 创建视频写入器
    out = cv2.VideoWriter(output_path, fourcc, original_fps, (width, height), isColor=False)
    if not out.isOpened():
        raise ValueError(f"无法创建输出视频：{output_path}")
    
    # 逐帧转换为黑白并写入
    frame_count = 0
    while frame_count < total_frames:
        ret, frame = cap.read()
        if ret:
            # 彩色转灰度
            gray_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
            out.write(gray_frame)
            frame_count += 1
        else:
            # 帧数不足时重复最后一帧补帧
            if frame_count > 0:
                out.write(gray_frame)
                frame_count += 1
            else:
                raise ValueError("视频无有效帧")
    
    # 释放资源
    cap.release()
    out.release()
    cv2.destroyAllWindows()
    
    print(f"✅ 黑白视频转换完成！")
    print(f"   输出路径：{output_path}")
    print(f"   分辨率：{width}x{height} | 帧率：{original_fps} | 总帧数：{total_frames}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='将视频转换为黑白（适配ColorSurge）')
    parser.add_argument('--input', required=True, help='输入视频路径（如./inputs/your_video.mp4）')
    parser.add_argument('--output', default='./inputs/raw_segment_14_gray.mp4', help='输出黑白视频路径')
    args = parser.parse_args()
    
    # 运行转换
    video_to_gray(args.input, args.output)
