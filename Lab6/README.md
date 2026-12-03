# Mã Scilab – Lab 6, CO2036, HK261

Trần Minh Dương – 2310609; Nguyễn Trung Kiên – 2311738.

Thư mục này là gốc repository mã Scilab. Các chương trình chạy độc lập, không cần source LaTeX, PDF hoặc công cụ Python/PowerShell của báo cáo.

## Các file

| File | Nội dung |
| --- | --- |
| `common.sci` | DTFT, xử lý pha, xuất đồ thị và kiểm tra sai số |
| `exercise03.sci` | Phổ của hàm mũ nhân quả và tổng bốn xung |
| `exercise04.sci` | Đáp ứng tần số của hệ LTI bậc hai |
| `exercise05.sci` | Phổ đầu ra hệ LTI |
| `problem41.sci` | Sinusoid chỉnh lưu và phổ công suất |
| `problem42.sci` | Phổ hàm mũ một phía và hai phía |
| `problem43.sci` | Xung tam giác và hệ số Fourier |
| `problem44.sci` | DTFS và định lý Parseval |
| `problem45.sci` | Phổ công suất của tổng các cosin |
| `problem49.sci` | DTFT các dãy rời rạc |
| `problem410.sci` | Biến đổi Fourier ngược |
| `problem411.sci` | Tín hiệu từ phần thực và phần ảo của phổ |
| `run_all.sci` | Chạy toàn bộ mô phỏng và kiểm tra |

## Chạy chương trình

Cần Scilab có hỗ trợ đồ họa. Tại console Scilab, chuyển đến thư mục này rồi chạy:

```scilab
exec("run_all.sci", -1);
```

Chạy riêng một bài:

```scilab
exec("exercise03.sci", -1);
```

Chương trình tự tạo thư mục `output/` bên trong repository để lưu 16 hình PNG, dữ liệu CSV và nhật ký chạy. Khi hoàn tất toàn bộ, console hiện `LAB 6: ALL CHECKS PASSED` và có file `output/SUCCESS.txt`. Thư mục `output/` được bỏ qua bởi `.gitignore`.

## Đưa lên Git

Thực hiện các lệnh Git tại chính thư mục này:

```powershell
git init -b main
git add .
git commit -m "Hoan thanh ma Scilab Lab 6"
```

Sau đó kết nối remote của repository bạn tạo và push. Chỉ các file `.sci`, README và cấu hình Git thuộc bộ mã được đưa vào commit.
