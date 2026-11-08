# DSP2627 Lab 4 — Scilab

Mã đã được sửa tại chính thư mục này và kiểm tra trên Scilab 2026.1.0. Tất cả đường dẫn dữ liệu lấy theo vị trí tệp, không phụ thuộc thư mục làm việc hoặc tên người dùng.

## Chạy

Trong Scilab:

~~~scilab
exec("duong_dan_den/LAB4_XLTHS_code/run_all.sce",-1);
~~~

Hoặc chạy PowerShell:

~~~powershell
.\run_all.ps1
~~~

Có thể chạy riêng từng LAB4_Ex*.sci. Hàm hỗ trợ nằm trong lab4_utils.sci. Không có lệnh tự động cài toolbox. Bài 5 dùng IPCV imread nếu đã nạp; nếu không, Java ImageIO đi kèm Scilab đảm nhận đọc ảnh. Các thuật toán xử lý được tính bằng Scilab. Khi dùng chế độ không có JVM (-nwni), phần đọc/ghi ảnh Java không khả dụng.

## Nội dung

- LAB4_Ex1_3.sci: kiểm tra các biến đổi Z bằng tổng số.
- LAB4_Ex4.sci: WAV, dạng sóng, FFT, STFT, mã hóa/giải mã mu-law. Mặc định không phát tiếng; đổi play_audio thành %t nếu muốn nghe.
- LAB4_Ex5.sci: histogram RGB, CDF equalization, blur trung bình 50x50, watermark alpha=0.2.
- LAB4_Ex6.sci: gấp-dịch, tổng đường chéo của tích ngoài, Toeplitz và convol; y=[1,2,-4,0,4,-2,-1], Ex=19, Ey=42.
- LAB4_Ex7.sci: gấp-dịch vòng, ma trận, FFT và cuộn tích chập tuyến tính; y=[4,-4,-3,0,3], năng lượng mỗi chu kỳ 19/50, công suất 3.8/10.

Dữ liệu WAV gốc có 2 kênh, 48 kHz, 24 bit và dài 15 giây (720000 mẫu/kênh), dù tên chứa 30sec. Tệp gốc không bị thay đổi.

## Kết quả

output/ chứa 10 hình PNG, các bảng CSV, audio_metrics.tex, image_metrics.tex, WAV tái tạo mono PCM 16 bit, run_log.txt và SUCCESS.txt. Lần chạy mới xóa marker/log của lần cũ trước khi kiểm tra. Dòng cuối log thành công là ALL LAB 4 CHECKS PASSED.

Bản Scilab 2026 dùng hot(n), gray(n); không dùng các tên hotcolormap/graycolormap cũ. Ảnh RGB ban đầu được xuất bằng bộ mã hóa PNG của Java để tránh lỗi texture RGB ở bộ xuất hình Scilab; có kiểm tra so sánh từng điểm ảnh sau đọc lại. Các hình xử lý ảnh xám và đồ thị được xuất trực tiếp từ Scilab.

Kiểm chứng độc lập các tệp kết quả và báo cáo (chỉ cần Python chuẩn):

~~~powershell
py -3.13 .\verify_results.py
~~~

Báo cáo dùng hình và số liệu trực tiếp từ output/ nên cần giữ cấu trúc hai thư mục khi di chuyển dự án.
