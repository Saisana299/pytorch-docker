import torch
import sys

def check_gpu():
    print(f"Python Version: {sys.version}")
    print(f"PyTorch Version: {torch.__version__}")

    # CUDAが使えるか確認
    if torch.cuda.is_available():
        print("\n✅ CUDA is available!")

        # GPUの数を取得
        device_count = torch.cuda.device_count()
        print(f"   Device Count: {device_count}")

        for i in range(device_count):
            gpu_name = torch.cuda.get_device_name(i)
            # VRAM容量を取得 (概算)
            vram_gb = torch.cuda.get_device_properties(i).total_memory / 1e9
            print(f"   GPU {i}: {gpu_name} ({vram_gb:.2f} GB)")

            # 実際に計算してみる (Tensorテスト)
            try:
                x = torch.rand(5, 3).cuda(i)
                y = torch.rand(5, 3).cuda(i)
                z = x + y
                print(f"   👉 Tensor computation test on GPU {i}: Passed")
                print(f"      (Result shape: {z.shape}, Device: {z.device})")
            except Exception as e:
                print(f"   ❌ Tensor computation failed: {e}")

        # CUDAバージョン
        print(f"\n   CUDA Version in PyTorch: {torch.version.cuda}")

        # cuDNNバージョン (Deep Learning高速化ライブラリ)
        if torch.backends.cudnn.is_available():
            print(f"   cuDNN Version: {torch.backends.cudnn.version()}")
        else:
            print("   cuDNN is NOT available.")

    else:
        print("\n❌ CUDA is NOT available. Running on CPU.")

if __name__ == "__main__":
    check_gpu()