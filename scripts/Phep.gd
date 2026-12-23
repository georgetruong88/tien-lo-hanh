extends Node
class_name Phep
## TAM TẠNG PHÁP QUYỂN (Tây Du Ký): 72 phép Địa Sát (Tôn Ngộ Không) — kích hoạt khi HẠ ĐỊCH;
## 36 phép Thiên Cang (Trư Bát Giới) — kích hoạt khi TRÚNG ĐÒN; 18 phép Sa Môn (Sa Tăng) —
## kích hoạt khi NHẶT vật phẩm. Mỗi lần kích hoạt LĨNH NGỘ một phép có tên — sưu tầm đủ bộ.

const DIA_SAT := [
	"Thông U", "Khu Thần", "Đảm Sơn", "Cấm Thủy", "Tá Phong", "Bố Vụ", "Kỳ Tình", "Đảo Vũ",
	"Tọa Hỏa", "Nhập Thủy", "Yểm Nhật", "Ngự Phong", "Chử Thạch", "Thổ Diệm", "Thôn Đao", "Hồ Thiên",
	"Thần Hành", "Lý Thủy", "Trượng Giải", "Phân Thân", "Ẩn Hình", "Tục Đầu", "Định Thân", "Trảm Yêu",
	"Thỉnh Tiên", "Truy Hồn", "Nhiếp Hồn", "Chiêu Vân", "Thủ Nguyệt", "Ban Vận", "Giá Mộng", "Chi Li",
	"Ký Trượng", "Đoạn Lưu", "Nhương Tai", "Giải Ách", "Hoàng Bạch", "Kiếm Thuật", "Xạ Phúc", "Thổ Hành",
	"Tinh Số", "Bố Trận", "Giả Hình", "Thôn Hình", "Phún Hóa", "Chỉ Hóa", "Thi Giải", "Di Cảnh",
	"Chiêu Lai", "Nhĩ Khứ", "Tụ Thú", "Điều Cầm", "Khí Cấm", "Đại Lực", "Thấu Thạch", "Sinh Quang",
	"Chướng Phục", "Đạo Thuật", "Tự Tại", "Thần Quang", "Bế Khí", "Niết Tố", "Hóa Thủy", "Thác Thiên",
	"Tróc Ảnh", "Mộng Du", "Thâu Thiên", "Hoán Nhật", "Phi Sa", "Tẩu Thạch", "Hoành Không", "Đằng Nhảy",
]
const THIEN_CANG := [
	"Oát Toàn Tạo Hóa", "Điên Đảo Âm Dương", "Di Tinh Hoán Đẩu", "Hồi Thiên Phản Nhật",
	"Hô Phong Hoán Vũ", "Chấn Sơn Hám Địa", "Giá Vụ Đằng Vân", "Hoạch Giang Thành Lục",
	"Tung Địa Kim Quang", "Phiên Giang Giảo Hải", "Chỉ Địa Thành Cương", "Ngũ Hành Đại Độn",
	"Lục Giáp Kỳ Môn", "Nghịch Tri Vị Lai", "Tiên Tri Cát Hung", "Can Toàn Nhật Nguyệt",
	"Hồi Phong Phản Hỏa", "Chưởng Ác Ngũ Lôi", "Tiềm Uyên Súc Địa", "Phi Thân Thác Tích",
	"Cửu Tức Phục Khí", "Đạo Xuất Nguyên Dương", "Hàng Long Phục Hổ", "Bổ Thiên Dục Nhật",
	"Thôi Sơn Điền Hải", "Chỉ Thạch Thành Kim", "Chính Lập Vô Ảnh", "Thai Hóa Dịch Hình",
	"Đại Tiểu Như Ý", "Hoa Khai Khoảnh Khắc", "Du Thần Ngự Khí", "Cách Viên Động Sát",
	"Hồi Thiên Cứu Thế", "Thủy Hỏa Bất Xâm", "Trường Sinh Bất Lão", "Phúc Địa Phiên Thiên",
]
const SA_MON := [
	"Tĩnh Tâm Chú", "Hàng Yêu Trượng Pháp", "Lưu Sa Độn", "Thủy Phủ Tàng Thân",
	"Trầm Hà Định Ba", "Cửu Khúc Châu Quang", "Hộ Pháp Kim Thân", "Tích Thủy Thành Châu",
	"Bối Sơn Độ Hà", "Nhẫn Nhục Bất Hoại", "Khiết Tịnh Lưu Ly", "Trì Giới Sinh Huệ",
	"Vô Niệm Vô Trần", "Bát Nhã Chiếu Lộ", "Từ Bi Phổ Độ", "Khổ Hải Từ Phàm",
	"Định Thủy Thần Châu", "Quy Nguyên Nhất Khí",
]

static func list_of(school: String) -> Array:
	match school:
		"tc": return THIEN_CANG
		"sm": return SA_MON
		_: return DIA_SAT

static func school_label(school: String) -> String:
	match school:
		"tc": return "Thiên Cang"
		"sm": return "Sa Môn"
		_: return "Địa Sát"
