from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from pathlib import Path

out = Path(__file__).resolve().parent / 'Dien.docx'
doc = Document()
sec = doc.sections[0]
sec.page_width = Inches(8.27); sec.page_height = Inches(11.69)
sec.top_margin = Inches(.62); sec.bottom_margin = Inches(.62)
sec.left_margin = Inches(.72); sec.right_margin = Inches(.72)
normal = doc.styles['Normal']; normal.font.name = 'Arial'; normal.font.size = Pt(10)
normal.paragraph_format.space_after = Pt(4)
for name,size in [('Heading 1',13),('Heading 2',11)]:
    st=doc.styles[name]; st.font.name='Arial'; st.font.size=Pt(size); st.font.bold=True; st.font.color.rgb=RGBColor(31,78,121)

def heading(text, level=1): doc.add_heading(text, level=level)
def para(text):
    p=doc.add_paragraph(text); p.alignment=WD_ALIGN_PARAGRAPH.JUSTIFY; return p
def bullet(text): doc.add_paragraph(text, style='List Bullet')
def table(rows):
    t=doc.add_table(rows=0, cols=len(rows[0])); t.style='Table Grid'; t.alignment=WD_TABLE_ALIGNMENT.CENTER
    for ri, values in enumerate(rows):
        cells=t.add_row().cells
        for ci,value in enumerate(values):
            cells[ci].text=value; cells[ci].vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
            for p in cells[ci].paragraphs:
                p.paragraph_format.space_after=Pt(1)
                for r in p.runs:
                    r.font.name='Arial'; r.font.size=Pt(9)
                    if ri==0: r.bold=True

p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
r=p.add_run('ĐẶC TẢ YÊU CẦU PHẦN MỀM'); r.bold=True; r.font.name='Arial'; r.font.size=Pt(17); r.font.color.rgb=RGBColor(31,78,121)
p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
r=p.add_run('WEBSITE ĐẶT VÉ XEM PHIM CINETICKET'); r.bold=True; r.font.size=Pt(15)
table([['Thông tin','Giá trị','Thông tin','Giá trị'],['Phiên bản','1.0','Ngày lập','01/12/2026'],['Người lập','................................','Lớp','................................']])
heading('1. Mục đích và phạm vi')
para('CineTicket là website giúp khách hàng tra cứu phim, rạp và suất chiếu; chọn ghế; đặt vé; thanh toán mô phỏng và nhận vé điện tử có mã QR. Nhân viên/quản lý cập nhật danh mục phim, bán vé tại quầy và kiểm tra vé. Hai module tiêu biểu của bài là SP – quản lý phim và HD – hóa đơn/bán vé. Ứng dụng hiện có frontend React/TypeScript, backend Spring Boot/Java và cơ sở dữ liệu MySQL.')
heading('2. Tác nhân')
for s in ['Khách: xem phim/lịch chiếu, giữ ghế, thanh toán và xem vé.','Nhân viên (STAFF): bán vé tại quầy, ghi nhận CASH/CARD và soát vé.','Quản lý (MANAGER): quản lý phim, rạp/phòng/ghế, suất chiếu và giao dịch.','Quản trị viên (ADMIN): các quyền quản lý và phân quyền tài khoản.']: bullet(s)
heading('3. Yêu cầu chức năng')
for s in ['Quản lý phim: tạo, xem, sửa, xóa phim; quản lý thể loại, thời lượng, ngày phát hành, poster và trạng thái.','Tra cứu phim và suất chiếu theo ngày/rạp; hiển thị sơ đồ ghế, tình trạng AVAILABLE/đã giữ/đã bán.','Đặt vé trực tuyến: chọn ghế, tạo booking giữ chỗ 10 phút, thanh toán mô phỏng, nhận vé QR.','Bán tại quầy: nhân viên chọn suất và tối đa 8 ghế, nhập thông tin khách, ghi nhận phương thức thanh toán và xuất vé QR.','Quản lý người dùng, rạp/phòng/ghế, lịch chiếu, lịch sử đặt vé, check-in và dashboard doanh thu.']: bullet(s)
heading('4. Kịch bản chính SP — Quản lý phim')
para('Quản lý đăng nhập và mở trang Quản lý phim. Người dùng chọn Thêm phim, nhập tiêu đề, mô tả, thời lượng, ngày phát hành, poster, đạo diễn, diễn viên, trạng thái và thể loại; hoặc chọn phim có sẵn để sửa. Frontend kiểm tra dữ liệu bắt buộc rồi gửi yêu cầu đến API quản trị. Backend xác thực quyền MANAGER/ADMIN, kiểm tra ràng buộc và lưu phim cùng thể loại. Khi lưu thành công, danh sách quản trị được tải lại và phim hiển thị ở danh mục công khai theo trạng thái.')

doc.add_page_break()
heading('5. Kịch bản chính HD — Lập hóa đơn và bán vé tại quầy')
para('Nhân viên mở màn hình Bán vé tại quầy, chọn ngày, suất chiếu và các ghế AVAILABLE (tối đa 8 ghế). Nhân viên nhập tên khách; số điện thoại/email có thể để trống; chọn CASH hoặc CARD, rồi xác nhận đã thu tiền. Frontend gửi showtimeId, seatIds, thông tin khách và phương thức thanh toán đến API bán tại quầy. Backend kiểm tra quyền STAFF/MANAGER/ADMIN, khóa suất chiếu để tránh tranh chấp, kiểm tra lại ghế, tạo khách (nếu cần), booking trạng thái PAID, payment và một ticket QR cho mỗi ghế. Khi thành công, màn hình hiển thị mã đơn, tổng thu và vé để xem/in.')
heading('6. Luồng trực tuyến và ngoại lệ')
para('Khách đăng nhập, chọn phim/suất/ghế và giữ chỗ; hệ thống tạo booking PENDING có thời hạn 10 phút. Khách thanh toán mô phỏng; nếu thành công, đơn chuyển PAID và phát hành vé QR. Đơn quá hạn được giải phóng ghế. Nếu ghế vừa được giữ/bán, suất bị đóng, thanh toán thất bại hoặc quyền không đủ, hệ thống không phát vé thành công, báo lỗi và cho tải lại dữ liệu ghế.')
heading('7. Quy tắc nghiệp vụ')
for s in ['Một ghế không thể được giữ/bán trùng trong cùng suất; backend kiểm tra lại trong transaction.','Mỗi vé QR gắn với một ghế và một booking; mã vé là duy nhất.','Một booking chỉ được thanh toán khi còn hợp lệ; thời gian giữ chỗ mặc định 10 phút.','Bán tại quầy giới hạn tối đa 8 ghế/giao dịch; chỉ nhân viên có quyền mới sử dụng.','Danh sách/menu bị ẩn ở frontend không thay thế cho kiểm tra phân quyền của backend.']: bullet(s)
heading('8. Yêu cầu phi chức năng và phạm vi')
para('Giao diện tiếng Việt, phản hồi rõ khi dữ liệu ghế thay đổi; API và giao dịch phải bảo đảm nhất quán giữa booking, payment và ticket. Mật khẩu/secret không ghi vào báo cáo công khai. Thanh toán hiện là mô phỏng; CASH/CARD tại quầy chỉ ghi nhận nghiệp vụ, chưa kết nối ngân hàng hoặc máy POS. Các chức năng nêu trên căn cứ mã nguồn CineTicket tại ticket2; thông tin người lập/lớp cần bổ sung trước khi nộp.')

doc.save(out)
print(out)