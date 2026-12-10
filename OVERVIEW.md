# VOLUNTEER CONNECT

## Nền tảng khám phá và kết nối cơ hội tình nguyện xuyên tổ chức tích hợp trí tuệ nhân tạo

> **Tagline:** Tìm đúng cơ hội -- Kết nối đúng người -- Lan tỏa giá trị
> cộng đồng.\
> **Tên đội:** SMILE\
> **Đề tài:** Xây dựng nền tảng Volunteer Connect ứng dụng học máy để
> gợi ý và kết nối cơ hội tình nguyện phù hợp.\
> **Challenge:** Open Innovation -- Sáng tạo mở

------------------------------------------------------------------------

# CHƯƠNG 1. GIỚI THIỆU ĐỀ TÀI

## 1.1. Đặt vấn đề

Hoạt động tình nguyện là một phần quan trọng trong đời sống sinh viên và
cộng đồng. Thông qua các hoạt động như dạy học, bảo vệ môi trường, hỗ
trợ người có hoàn cảnh khó khăn, hiến máu và tổ chức sự kiện cộng đồng,
người tham gia có thể đóng góp thời gian, kiến thức và kỹ năng để tạo ra
giá trị xã hội.

Tuy nhiên, thông tin về các cơ hội tình nguyện hiện được phân tán trên
nhiều kênh: fanpage, nhóm Facebook, Zalo, website của tổ chức và các
biểu mẫu đăng ký riêng. Người muốn tham gia thường phải theo dõi nhiều
nguồn, tìm kiếm thủ công và tự đối chiếu thời gian, địa điểm, lĩnh vực
cũng như yêu cầu của từng hoạt động. Đặc biệt, sinh viên chưa tham gia
câu lạc bộ hoặc đội nhóm tình nguyện thường khó tiếp cận các cơ hội nằm
ngoài mạng lưới quen thuộc.

Ở chiều ngược lại, các câu lạc bộ, đội nhóm sinh viên và tổ chức xã hội
có thể gặp khó khăn khi muốn tiếp cận tình nguyện viên từ trường đại học
hoặc cộng đồng khác. Một tổ chức có thể cần người biết thiết kế, lập
trình, truyền thông, ngoại ngữ hoặc giảng dạy nhưng chưa có một kênh
khám phá nguồn lực chung để tiếp cận những người phù hợp.

Các mạng xã hội và công cụ biểu mẫu hiện có vẫn hữu ích cho truyền
thông, trao đổi và thu thập đăng ký trong từng tổ chức. Khoảng trống mà
đề tài hướng đến không phải là thay thế những công cụ này, mà là tạo ra
một lớp khám phá và kết nối xuyên tổ chức, nơi cơ hội tình nguyện được
chuẩn hóa, tìm kiếm và so sánh trên cùng một nền tảng.

Bên cạnh việc tập trung dữ liệu, một vấn đề khác là người dùng thường
phải tự đọc nhiều mô tả hoạt động để xác định cơ hội nào phù hợp với bản
thân. Cách tìm kiếm chỉ dựa trên từ khóa có thể bỏ sót những cơ hội có
nội dung tương đồng nhưng sử dụng cách diễn đạt khác nhau. Ví dụ, người
dùng quan tâm đến "dạy học cho trẻ em" có thể không tìm thấy hoạt động
được mô tả là "hỗ trợ học tập cho học sinh có hoàn cảnh khó khăn".

Vì vậy, đề tài đề xuất xây dựng **Volunteer Connect**, một nền tảng khám
phá và kết nối cơ hội tình nguyện xuyên tổ chức, tích hợp các phương
pháp trí tuệ nhân tạo không sinh nội dung để phân tích mức độ phù hợp
giữa hồ sơ, sở thích của tình nguyện viên và yêu cầu của hoạt động.

AI trong đề tài không được sử dụng để tạo bài viết, chatbot trả lời tự
do hay sinh nội dung quảng bá. Thay vào đó, hệ thống sử dụng mô hình
biểu diễn ngữ nghĩa, thuật toán tính điểm tương đồng và các phương pháp
học máy để phân loại, xếp hạng và phát hiện dữ liệu bất thường. Kết quả
AI là điểm số, nhãn phân loại và thứ hạng có thể giải thích, không phải
văn bản do mô hình sinh ra.

## 1.2. Mục tiêu và phạm vi đề tài

### 1.2.1. Mục tiêu tổng quát

Xây dựng một ứng dụng đa nền tảng giúp tình nguyện viên khám phá cơ hội
từ nhiều tổ chức, đồng thời hỗ trợ các tổ chức đăng tải và tiếp cận
nguồn lực tình nguyện bên ngoài mạng lưới hiện có. Ứng dụng tích hợp
mô-đun AI nhằm nâng cao khả năng tìm kiếm và gợi ý cơ hội phù hợp dựa
trên dữ liệu có cấu trúc và mức độ tương đồng ngữ nghĩa.

### 1.2.2. Mục tiêu cụ thể

1.  Xây dựng hệ thống quản lý thông tin tổ chức và cơ hội tình nguyện
    tập trung.
2.  Cho phép tìm kiếm, lọc và xem chi tiết cơ hội theo lĩnh vực, địa
    điểm, thời gian, kỹ năng và trạng thái tuyển dụng.
3.  Cung cấp hồ sơ tổ chức cùng trạng thái xác minh và cơ chế kiểm duyệt
    bài đăng.
4.  Hỗ trợ tổ chức gửi thông tin cơ hội mà không buộc họ thay đổi biểu
    mẫu đăng ký đang sử dụng.
5.  Xây dựng hồ sơ tình nguyện viên ở mức tối thiểu, gồm sở thích, kỹ
    năng, khu vực và thời gian có thể tham gia.
6.  Phát triển mô-đun AI gợi ý cơ hội dựa trên mức độ phù hợp giữa hồ sơ
    tình nguyện viên và nội dung hoạt động.
7.  Cung cấp lý do giải thích cho kết quả gợi ý, chẳng hạn phù hợp về
    lĩnh vực, kỹ năng hoặc địa điểm.
8.  Kiểm thử chức năng, đánh giá chất lượng gợi ý trên tập dữ liệu thử
    nghiệm và đánh giá trải nghiệm người dùng.

### 1.2.3. Đối tượng sử dụng

**Tình nguyện viên** - Sinh viên muốn tham gia hoạt động nhưng chưa
thuộc câu lạc bộ hoặc đội nhóm. - Người muốn tìm cơ hội bên ngoài trường
học hoặc mạng lưới quen thuộc. - Người có kỹ năng chuyên môn muốn đóng
góp cho cộng đồng. - Người cần lựa chọn hoạt động theo địa điểm, thời
gian, lĩnh vực và yêu cầu.

**Đơn vị tổ chức** - Câu lạc bộ, đội sinh viên tình nguyện. - Đoàn Thanh
niên, Hội Sinh viên và đơn vị trực thuộc. - Tổ chức xã hội, tổ chức phi
lợi nhuận và cơ sở cộng đồng. - Nhóm thiện nguyện cần tuyển tình nguyện
viên phổ thông hoặc có kỹ năng chuyên môn.

**Quản trị viên** - Kiểm duyệt thông tin tổ chức và cơ hội. - Xử lý báo
cáo vi phạm. - Quản lý trạng thái xác minh và trạng thái hiển thị của dữ
liệu.

### 1.2.4. Phạm vi chức năng

**Phạm vi triển khai trong phiên bản đồ án/MVP** - Đăng ký, đăng nhập và
quản lý hồ sơ cơ bản. - Xem danh sách, tìm kiếm và lọc cơ hội tình
nguyện. - Xem chi tiết hoạt động và hồ sơ tổ chức. - Gửi cơ hội mới và
theo dõi trạng thái kiểm duyệt. - Admin phê duyệt, từ chối, chỉnh sửa
hoặc đóng bài đăng. - Quản lý trạng thái xác minh tổ chức. - Gợi ý cơ
hội bằng mô-đun AI. - Hiển thị điểm phù hợp và các yếu tố đóng góp vào
điểm. - Báo cáo cơ hội có dấu hiệu sai lệch hoặc vi phạm. - Chuyển người
dùng đến liên kết đăng ký chính thức của tổ chức.

**Ngoài phạm vi phiên bản đầu** - Mạng xã hội, newsfeed và nhắn tin
riêng. - Thu tiền, quyên góp hoặc quản lý tài chính thiện nguyện. - Tự
động xác nhận giờ tình nguyện. - Xác minh pháp lý toàn diện đối với mọi
tổ chức. - Hệ thống quản lý nhân sự tình nguyện chuyên sâu cho từng tổ
chức. - Chatbot sinh nội dung hoặc AI tạo mô tả hoạt động. - Ứng dụng AI
để đánh giá phẩm chất, đạo đức hoặc mức độ đáng tin cậy của cá nhân.

### 1.2.5. Phạm vi dữ liệu và giả định

Trong giai đoạn thử nghiệm, dữ liệu cơ hội có thể được nhập thủ công bởi
nhóm phát triển, cung cấp bởi các tổ chức tham gia pilot hoặc tổng hợp
từ nguồn công khai khi được phép. Dữ liệu thử nghiệm phải được gắn nhãn
nguồn và thời điểm cập nhật.

Hệ thống không mặc định rằng một tổ chức đã được xác minh chỉ vì có tài
khoản hoặc email hợp lệ. Trạng thái xác minh phản ánh các bước kiểm tra
thông tin mà nền tảng đã thực hiện, không phải chứng nhận pháp lý hoặc
bảo đảm tuyệt đối về chất lượng hoạt động.

## 1.3. Định hướng giải pháp

Volunteer Connect được định hướng là **Volunteer Opportunity Aggregator
& Connector** -- nền tảng tập trung khám phá, chuẩn hóa và kết nối cơ
hội tình nguyện xuyên tổ chức.

Giải pháp gồm bốn nhóm thành phần:

1.  **Opportunity Discovery:** tập trung danh sách cơ hội, tìm kiếm và
    lọc theo các tiêu chí thống nhất.
2.  **Organization Directory:** cung cấp hồ sơ tổ chức, lĩnh vực hoạt
    động và trạng thái xác minh.
3.  **Moderation:** kiểm duyệt cơ hội trước khi công khai, quản lý báo
    cáo và trạng thái hoạt động.
4.  **AI Matching:** phân tích hồ sơ tình nguyện viên và cơ hội để xếp
    hạng các hoạt động phù hợp.

### 1.3.1. Định hướng AI không sinh nội dung

Đề tài lựa chọn AI theo hướng **học máy dự đoán và hệ thống gợi ý**,
không sử dụng Generative AI để tạo văn bản.

#### A. Gợi ý cơ hội dựa trên tương đồng ngữ nghĩa và tiêu chí có cấu trúc

Mục tiêu là xếp hạng cơ hội theo mức độ phù hợp với từng tình nguyện
viên.

**Dữ liệu đầu vào của tình nguyện viên** - Lĩnh vực quan tâm: giáo dục,
môi trường, y tế cộng đồng, hỗ trợ xã hội, sự kiện... - Kỹ năng: thiết
kế, lập trình, truyền thông, ngoại ngữ, giảng dạy... - Địa điểm hoặc bán
kính di chuyển mong muốn. - Khung thời gian có thể tham gia. - Hình thức
tham gia: trực tiếp, trực tuyến hoặc kết hợp. - Phần giới thiệu/sở thích
tự nhập, nếu người dùng đồng ý cung cấp.

**Dữ liệu đầu vào của cơ hội** - Tiêu đề và mô tả. - Lĩnh vực, kỹ năng
yêu cầu. - Địa điểm, thời gian. - Hình thức tham gia. - Đối tượng phù
hợp và trạng thái tuyển dụng.

**Quy trình xử lý** 1. Chuẩn hóa dữ liệu hồ sơ và dữ liệu cơ hội. 2.
Chuyển phần văn bản mô tả thành vector biểu diễn ngữ nghĩa bằng mô hình
embedding đa ngôn ngữ có sẵn. 3. Tính cosine similarity giữa vector hồ
sơ và vector cơ hội. 4. Tính điểm phù hợp theo các tiêu chí có cấu trúc
như lĩnh vực, kỹ năng, địa điểm và thời gian. 5. Kết hợp các điểm thành
điểm xếp hạng tổng. 6. Loại bỏ cơ hội đã đóng, hết hạn hoặc không thỏa
mãn điều kiện bắt buộc. 7. Sắp xếp và trả về danh sách gợi ý cùng các
yếu tố giải thích.

**Công thức điểm đề xuất**

Gọi: - `S_sem`: độ tương đồng ngữ nghĩa giữa hồ sơ và mô tả cơ hội,
chuẩn hóa về \[0, 1\]. - `S_skill`: mức độ trùng khớp kỹ năng. -
`S_category`: mức độ phù hợp lĩnh vực quan tâm. - `S_location`: mức độ
phù hợp địa điểm. - `S_time`: mức độ phù hợp thời gian. - `S_format`:
mức độ phù hợp hình thức tham gia.

Điểm phù hợp ban đầu:

\[ Score(u,o)=100 `\times `{=tex}(
0.30S\_{sem}+0.25S\_{skill}+0.15S\_{category}
+0.10S\_{location}+0.10S\_{time}+0.10S\_{format}) \]

Trong đó `u` là hồ sơ tình nguyện viên và `o` là cơ hội tình nguyện.
Trọng số là cấu hình khởi đầu để thử nghiệm, không phải giá trị tối ưu
đã được chứng minh. Nhóm sẽ điều chỉnh trọng số dựa trên phản hồi người
dùng và kết quả đánh giá.

Các điều kiện bắt buộc như hoạt động đã đóng, thời gian không còn phù
hợp hoặc yêu cầu địa điểm không thể đáp ứng có thể được áp dụng như bộ
lọc trước khi xếp hạng, thay vì chỉ trừ điểm.

**Ví dụ giải thích kết quả** - Phù hợp lĩnh vực: Giáo dục. - Kỹ năng
tương thích: Thiết kế, truyền thông. - Địa điểm: Hà Nội, phù hợp khu vực
đã chọn. - Nội dung hoạt động có mức tương đồng ngữ nghĩa cao với sở
thích của người dùng.

Hệ thống chỉ hiển thị những yếu tố thực sự có trong dữ liệu. Không được
tạo lý do giải thích không có căn cứ.

#### B. Phân loại lĩnh vực hoạt động tự động

Mục tiêu là hỗ trợ quản trị viên gán nhãn sơ bộ cho cơ hội mới, giảm sự
thiếu nhất quán khi các tổ chức sử dụng cách gọi khác nhau.

-   Đầu vào: tiêu đề, mô tả và thông tin biểu mẫu của cơ hội.
-   Đầu ra: xác suất thuộc từng nhóm lĩnh vực như Giáo dục, Môi trường,
    Sức khỏe cộng đồng, Hỗ trợ xã hội, Sự kiện và Khác.
-   Phương pháp khả thi: TF-IDF kết hợp Logistic Regression hoặc mô hình
    phân loại văn bản đã huấn luyện sẵn.
-   Cơ chế an toàn: nếu độ tin cậy thấp, hệ thống không tự gán nhãn cuối
    cùng mà đánh dấu "Cần kiểm tra".
-   Quyền quyết định cuối cùng thuộc về quản trị viên.

Đây là chức năng hỗ trợ, không thay thế kiểm duyệt con người.

#### C. Phát hiện dữ liệu trùng lặp hoặc bất thường

Mục tiêu là cảnh báo các bài đăng có khả năng trùng lặp hoặc có dấu hiệu
spam để admin xem xét.

Các tín hiệu có thể sử dụng: - Tiêu đề và mô tả có độ tương đồng ngữ
nghĩa cao. - Cùng tổ chức, thời gian và địa điểm. - Nhiều bài đăng có
liên kết hoặc nội dung gần giống nhau. - Thiếu các trường thông tin bắt
buộc hoặc chứa liên kết không hợp lệ.

Ở phiên bản đầu, chức năng này nên được triển khai dưới dạng **cơ chế
phát hiện ứng viên trùng lặp và luật kiểm tra dữ liệu**, không tự động
kết luận một tổ chức hoặc bài đăng là gian lận. Có thể dùng cosine
similarity trên embedding để tìm cặp nội dung gần nhau, kết hợp ngưỡng
cảnh báo được kiểm tra thực nghiệm.

#### D. Phạm vi AI được ưu tiên

  -----------------------------------------------------------------------
  Mức ưu tiên             Chức năng AI            Lý do
  ----------------------- ----------------------- -----------------------
  Bắt buộc                Gợi ý và xếp hạng cơ    Trực tiếp giải quyết
                          hội                     khó khăn tìm kiếm và
                                                  tạo điểm khác biệt

  Nên có                  Phân loại lĩnh vực      Tăng tính nhất quán dữ
                                                  liệu, hỗ trợ quản trị

  Mở rộng                 Phát hiện bài đăng      Hỗ trợ kiểm duyệt và
                          tương tự/bất thường     giảm dữ liệu trùng
  -----------------------------------------------------------------------

Với thời gian và dữ liệu có hạn, nhóm nên hoàn thiện chức năng gợi ý
trước. Hai chức năng còn lại có thể được triển khai ở mức nguyên mẫu nếu
đủ nguồn lực.

### 1.3.2. Nguyên tắc thiết kế

-   Không thay thế Facebook, Zalo hoặc các kênh truyền thông hiện tại.
-   Không bắt buộc tổ chức chuyển sang hệ thống đăng ký mới.
-   Chuẩn hóa thông tin để người dùng có thể tìm kiếm và so sánh.
-   AI chỉ hỗ trợ xếp hạng, phân loại và cảnh báo; người dùng và admin
    giữ quyền quyết định.
-   Thu thập dữ liệu cá nhân ở mức tối thiểu.
-   Không dùng điểm AI làm căn cứ đánh giá phẩm chất hoặc độ tin cậy của
    con người.
-   Ưu tiên khả năng giải thích, kiểm thử và triển khai được trong phạm
    vi đồ án.

## 1.4. Bố cục đồ án

Đồ án được tổ chức thành sáu chương:

-   **Chương 1 -- Giới thiệu đề tài:** trình bày bối cảnh, vấn đề, mục
    tiêu, phạm vi và định hướng giải pháp.
-   **Chương 2 -- Khảo sát và phân tích yêu cầu:** khảo sát hiện trạng,
    xác định tác nhân, chức năng, quy trình nghiệp vụ và yêu cầu phi
    chức năng.
-   **Chương 3 -- Nền tảng lý thuyết và công nghệ sử dụng:** trình bày
    cơ sở lý thuyết về hệ thống gợi ý, xử lý ngôn ngữ tự nhiên,
    embedding, cơ sở dữ liệu và các công nghệ phát triển.
-   **Chương 4 -- Phân tích thiết kế, triển khai và đánh giá hệ thống:**
    mô tả kiến trúc, thiết kế giao diện, lớp, cơ sở dữ liệu, triển khai,
    kiểm thử và kết quả.
-   **Chương 5 -- Các giải pháp và đóng góp nổi bật:** phân tích điểm
    mới, giải pháp AI, cơ chế giải thích và đóng góp của sản phẩm.
-   **Chương 6 -- Kết luận và hướng phát triển:** tổng kết kết quả, hạn
    chế và định hướng tiếp theo.

------------------------------------------------------------------------

# CHƯƠNG 2. KHẢO SÁT VÀ PHÂN TÍCH YÊU CẦU

## 2.1. Khảo sát hiện trạng

### 2.1.1. Hiện trạng truyền thông và tìm kiếm cơ hội

Thông tin hoạt động tình nguyện hiện thường được đăng tải qua: - Fanpage
và nhóm Facebook của câu lạc bộ, trường học hoặc tổ chức. - Nhóm Zalo
dùng để trao đổi trong cộng đồng đã có. - Website riêng của tổ chức. -
Biểu mẫu Google Forms hoặc Microsoft Forms dùng để thu thập đăng ký. -
Các nền tảng chuyên biệt về tình nguyện.

Người dùng phải tự tìm kiếm trên nhiều kênh, kiểm tra tính cập nhật, đối
chiếu thông tin và xác định kênh đăng ký chính thức. Việc tìm kiếm theo
từ khóa đơn giản có thể bỏ sót các cơ hội có cách diễn đạt khác với từ
khóa người dùng nhập.

### 2.1.2. Khảo sát các giải pháp hiện có

  -----------------------------------------------------------------------
  Giải pháp               Điểm mạnh               Hạn chế/góc độ cần khảo
                                                  sát
  ----------------------- ----------------------- -----------------------
  Facebook Groups/Pages   Phạm vi truyền thông    Nội dung không đồng
                          rộng, cộng đồng đông    nhất, khó lọc và so
                                                  sánh xuyên tổ chức

  Zalo                    Trao đổi và điều phối   Chủ yếu phục vụ mạng
                          nhóm thuận tiện         lưới đã có

  Google Forms/Microsoft  Thu thập đăng ký đơn    Không phải công cụ khám
  Forms                   giản                    phá cơ hội

  GOOD SPOT               Định hướng kết nối sinh Cần kiểm thử trực tiếp
                          viên với hoạt động tình để xác định mức độ bao
                          nguyện                  phủ và trải nghiệm

  Bền Vững 360° -- Tình   Có thông tin về cơ hội  Cần khảo sát mức độ cập
  Nguyện                  và tổ chức              nhật và khả năng kết
                                                  nối xuyên trường

  iVolunteer Vietnam      Tổng hợp và truyền      Cần đánh giá thêm về dữ
                          thông cơ hội            liệu, xác minh và trải
                                                  nghiệm

  Idealist                Nền tảng quốc tế về cơ  Khác biệt về thị trường
                          hội cộng đồng và phi    và bối cảnh địa phương
                          lợi nhuận               

  GivePulse               Hỗ trợ kết nối và quản  Một số chức năng hướng
                          lý hoạt động tình       đến hệ sinh thái tổ
                          nguyện                  chức riêng
  -----------------------------------------------------------------------

**Nhận định:** Volunteer Connect không cạnh tranh bằng cách thay thế các
kênh truyền thông hoặc biểu mẫu hiện tại. Sản phẩm tập trung vào lớp dữ
liệu khám phá chung, khả năng tìm kiếm ngữ nghĩa và gợi ý cơ hội phù
hợp.

### 2.1.3. Kế hoạch khảo sát người dùng

Để tránh chỉ dựa trên quan sát chủ quan, nhóm dự kiến thực hiện: - Phỏng
vấn 10--15 sinh viên có nhu cầu tham gia tình nguyện. - Phỏng vấn ít
nhất 5 câu lạc bộ hoặc đội tình nguyện. - Phỏng vấn 1--2 tổ chức xã hội
hoặc cơ sở cộng đồng.

Các câu hỏi khảo sát tập trung vào: 1. Người dùng hiện tìm cơ hội ở đâu
và với tần suất nào? 2. Khó khăn lớn nhất khi tìm và lựa chọn hoạt động
là gì? 3. Tiêu chí nào ảnh hưởng nhiều nhất đến quyết định tham gia? 4.
Tổ chức hiện tuyển tình nguyện viên bằng cách nào? 5. Tổ chức có sẵn
sàng đăng thông tin lên một nền tảng khám phá chung không? 6. Người dùng
có muốn nhận gợi ý dựa trên kỹ năng, sở thích và lịch rảnh không? 7.
Những thông tin nào khiến người dùng tin tưởng hoặc nghi ngờ một cơ hội?

Kết quả khảo sát thực tế cần được bổ sung vào báo cáo cuối cùng, gồm số
người tham gia, phương pháp khảo sát, câu trả lời tổng hợp và các
insight rút ra. Không sử dụng số liệu giả định như kết quả khảo sát đã
hoàn thành.

## 2.2. Tổng quan chức năng

### 2.2.1. Biểu đồ use case tổng quát

**Tác nhân** - Guest: người truy cập chưa đăng nhập. - Volunteer: tình
nguyện viên đã đăng nhập. - Organization Representative: đại diện đơn vị
tổ chức. - Admin: quản trị viên.

``` mermaid
flowchart LR
    Guest[Khách]
    Volunteer[Tình nguyện viên]
    Org[Đại diện tổ chức]
    Admin[Quản trị viên]

    subgraph VC[Volunteer Connect]
      UC1((Xem cơ hội))
      UC2((Tìm kiếm và lọc))
      UC3((Xem chi tiết cơ hội))
      UC4((Quản lý hồ sơ cá nhân))
      UC5((Nhận gợi ý AI))
      UC6((Lưu cơ hội))
      UC7((Gửi cơ hội))
      UC8((Quản lý cơ hội đã gửi))
      UC9((Xem hồ sơ tổ chức))
      UC10((Kiểm duyệt cơ hội))
      UC11((Xác minh tổ chức))
      UC12((Xử lý báo cáo))
      UC13((Quản lý danh mục))
    end

    Guest --> UC1
    Guest --> UC2
    Guest --> UC3
    Guest --> UC9
    Volunteer --> UC1
    Volunteer --> UC2
    Volunteer --> UC3
    Volunteer --> UC4
    Volunteer --> UC5
    Volunteer --> UC6
    Volunteer --> UC9
    Org --> UC7
    Org --> UC8
    Org --> UC9
    Admin --> UC10
    Admin --> UC11
    Admin --> UC12
    Admin --> UC13
```

### 2.2.2. Biểu đồ use case phân rã

#### A. Phân rã chức năng khám phá và gợi ý cơ hội

``` mermaid
flowchart TB
    V[Tình nguyện viên]
    subgraph Discovery[Khám phá cơ hội]
      A((Khám phá cơ hội))
      B((Nhập từ khóa))
      C((Lọc theo tiêu chí))
      D((Xem chi tiết))
      E((Xem tổ chức))
      F((Xem gợi ý AI))
      G((Xem lý do phù hợp))
      H((Mở liên kết đăng ký))
      A --> B
      A --> C
      A --> D
      A --> F
      D --> E
      F --> G
      D --> H
    end
    V --> A
```

#### B. Phân rã chức năng quản lý và kiểm duyệt

``` mermaid
flowchart TB
    O[Đại diện tổ chức]
    A[Admin]
    subgraph Management[Quản lý cơ hội]
      M1((Gửi cơ hội))
      M2((Sửa thông tin chờ duyệt))
      M3((Theo dõi trạng thái))
      M4((Kiểm tra dữ liệu))
      M5((Phê duyệt/Từ chối))
      M6((Đóng cơ hội))
      M7((Xử lý báo cáo))
      M1 --> M4
      M4 --> M5
    end
    O --> M1
    O --> M2
    O --> M3
    A --> M4
    A --> M5
    A --> M6
    A --> M7
```

### 2.2.3. Quy trình nghiệp vụ

#### Quy trình A -- Tình nguyện viên tìm kiếm và đăng ký

``` mermaid
flowchart TD
    A([Bắt đầu]) --> B[Truy cập Volunteer Connect]
    B --> C[Khám phá danh sách cơ hội]
    C --> D{Có sử dụng bộ lọc?}
    D -- Có --> E[Chọn lĩnh vực, địa điểm, thời gian]
    D -- Không --> F[Hiển thị danh sách hiện tại]
    E --> G[Hiển thị kết quả]
    F --> G
    G --> H[Chọn một cơ hội]
    H --> I[Xem mô tả và thông tin tổ chức]
    I --> J{Muốn xem gợi ý AI?}
    J -- Có --> K[Hiển thị điểm phù hợp và lý do]
    J -- Không --> L[Tiếp tục xem chi tiết]
    K --> L
    L --> M{Cơ hội còn tuyển?}
    M -- Không --> N[Thông báo cơ hội đã đóng/hết hạn]
    M -- Có --> O[Mở liên kết đăng ký chính thức]
    O --> P([Kết thúc])
    N --> P
```

#### Quy trình B -- Tổ chức gửi cơ hội và admin kiểm duyệt

``` mermaid
flowchart TD
    A([Bắt đầu]) --> B[Đại diện tổ chức nhập thông tin]
    B --> C[Kiểm tra trường bắt buộc và URL]
    C --> D{Dữ liệu hợp lệ?}
    D -- Không --> E[Thông báo lỗi để bổ sung]
    E --> B
    D -- Có --> F[Lưu cơ hội trạng thái Pending]
    F --> G[AI phân loại/gợi ý cảnh báo nếu được bật]
    G --> H[Admin xem nội dung và thông tin tổ chức]
    H --> I{Đạt yêu cầu?}
    I -- Không --> J[Từ chối và ghi lý do]
    I -- Có --> K[Phê duyệt và công khai]
    K --> L[Theo dõi thời hạn và trạng thái]
    L --> M[Đóng hoặc đánh dấu hết hạn]
    J --> N([Kết thúc])
    M --> N
```

#### Quy trình C -- Gợi ý cơ hội bằng AI

``` mermaid
flowchart TD
    A([Bắt đầu]) --> B[Đọc hồ sơ và tùy chọn người dùng]
    B --> C[Đọc danh sách cơ hội còn hiệu lực]
    C --> D[Chuẩn hóa trường dữ liệu]
    D --> E[Tạo/đọc vector embedding]
    E --> F[Tính tương đồng ngữ nghĩa]
    F --> G[Tính điểm kỹ năng, lĩnh vực, địa điểm, thời gian]
    G --> H[Kết hợp điểm và áp dụng bộ lọc bắt buộc]
    H --> I[Sắp xếp cơ hội]
    I --> J[Trả về Top-N cùng yếu tố giải thích]
    J --> K([Kết thúc])
```

## 2.3. Đặc tả chức năng

### 2.3.1. Đặc tả use case A -- Tìm kiếm và xem cơ hội tình nguyện

  -----------------------------------------------------------------------
  Thuộc tính                          Mô tả
  ----------------------------------- -----------------------------------
  Mã use case                         UC-01

  Tên                                 Tìm kiếm và xem cơ hội

  Tác nhân chính                      Guest, Volunteer

  Mục tiêu                            Tìm được hoạt động phù hợp và xem
                                      thông tin cần thiết

  Tiền điều kiện                      Hệ thống hoạt động; dữ liệu cơ hội
                                      đã được công khai

  Hậu điều kiện                       Người dùng xem được chi tiết cơ hội
                                      hoặc được chuyển đến trang đăng ký
                                      ngoài
  -----------------------------------------------------------------------

**Luồng chính** 1. Người dùng mở màn hình khám phá. 2. Hệ thống hiển thị
các cơ hội đang được công khai. 3. Người dùng nhập từ khóa hoặc chọn bộ
lọc. 4. Hệ thống kiểm tra điều kiện và truy vấn dữ liệu. 5. Hệ thống
hiển thị danh sách kết quả. 6. Người dùng chọn một cơ hội. 7. Hệ thống
hiển thị mô tả, thời gian, địa điểm, kỹ năng yêu cầu, tổ chức và trạng
thái tuyển dụng. 8. Người dùng nhấn đăng ký. 9. Hệ thống mở liên kết
đăng ký chính thức.

**Luồng thay thế/ngoại lệ** - Không có kết quả: hiển thị thông báo và đề
xuất nới lỏng bộ lọc. - Cơ hội đã đóng: hiển thị trạng thái và không
khuyến khích đăng ký. - Liên kết đăng ký không hợp lệ: thông báo lỗi và
cung cấp thông tin liên hệ nếu có. - Mất kết nối: thông báo không thể
tải dữ liệu và cho phép thử lại.

**Dữ liệu đầu vào:** từ khóa, lĩnh vực, địa điểm, khoảng thời gian, hình
thức tham gia.\
**Dữ liệu đầu ra:** danh sách cơ hội và thông tin chi tiết.

### 2.3.2. Đặc tả use case B -- Nhận gợi ý cơ hội bằng AI

  -----------------------------------------------------------------------
  Thuộc tính                          Mô tả
  ----------------------------------- -----------------------------------
  Mã use case                         UC-02

  Tên                                 Nhận gợi ý cơ hội phù hợp

  Tác nhân chính                      Volunteer

  Mục tiêu                            Xếp hạng cơ hội theo mức độ phù hợp
                                      với hồ sơ và tùy chọn

  Tiền điều kiện                      Người dùng đã đăng nhập và có hồ sơ
                                      tối thiểu; hệ thống có cơ hội đang
                                      mở

  Hậu điều kiện                       Danh sách gợi ý được hiển thị cùng
                                      điểm và yếu tố giải thích
  -----------------------------------------------------------------------

**Luồng chính** 1. Người dùng mở mục "Dành cho bạn". 2. Hệ thống đọc các
trường hồ sơ được người dùng cho phép sử dụng. 3. Hệ thống lấy danh sách
cơ hội đã được duyệt và chưa hết hạn. 4. Mô-đun AI chuẩn hóa dữ liệu,
tạo hoặc truy xuất embedding. 5. Mô-đun tính độ tương đồng ngữ nghĩa và
các điểm thành phần. 6. Hệ thống áp dụng điều kiện bắt buộc và xếp hạng.
7. Hệ thống trả về danh sách Top-N cơ hội. 8. Giao diện hiển thị điểm
phù hợp và các yếu tố đóng góp. 9. Người dùng có thể mở chi tiết hoặc
điều chỉnh hồ sơ/tùy chọn.

**Luồng thay thế/ngoại lệ** - Hồ sơ chưa đủ thông tin: hiển thị yêu cầu
bổ sung một số tiêu chí, nhưng vẫn cho phép xem danh sách phổ biến. -
Không có cơ hội phù hợp: hiển thị kết quả gần nhất hoặc hướng dẫn mở
rộng tiêu chí. - Mô-đun AI không khả dụng: chuyển về tìm kiếm và lọc
thông thường. - Embedding chưa được tạo: tạo theo yêu cầu hoặc sử dụng
bộ điểm cấu trúc tạm thời. - Điểm số không đủ tin cậy: không hiển thị
nhãn "rất phù hợp"; chỉ hiển thị danh sách và thông tin tiêu chí.

**Dữ liệu đầu vào:** lĩnh vực, kỹ năng, địa điểm, thời gian, hình thức
tham gia, mô tả sở thích tùy chọn.\
**Dữ liệu đầu ra:** danh sách cơ hội, điểm phù hợp, điểm thành phần và
lý do giải thích.

### 2.3.3. Đặc tả use case C -- Gửi cơ hội tình nguyện

  -----------------------------------------------------------------------
  Thuộc tính                          Mô tả
  ----------------------------------- -----------------------------------
  Mã use case                         UC-03

  Tác nhân chính                      Đại diện tổ chức

  Mục tiêu                            Gửi thông tin hoạt động để nền tảng
                                      kiểm duyệt và công khai

  Tiền điều kiện                      Người gửi có quyền gửi thông tin
                                      theo chính sách hệ thống

  Hậu điều kiện                       Cơ hội được lưu ở trạng thái
                                      Pending
  -----------------------------------------------------------------------

**Luồng chính** 1. Người gửi mở biểu mẫu đăng cơ hội. 2. Nhập tên, mô
tả, lĩnh vực, địa điểm, thời gian, kỹ năng và liên kết đăng ký. 3. Hệ
thống kiểm tra dữ liệu bắt buộc và định dạng URL. 4. Người gửi xác nhận
gửi. 5. Hệ thống lưu bản ghi ở trạng thái Pending. 6. Hệ thống thông báo
gửi thành công và cung cấp mã tham chiếu.

**Ngoại lệ:** thiếu trường bắt buộc, thời gian không hợp lệ, URL sai
định dạng hoặc nội dung có dấu hiệu trùng lặp cần admin xem xét.

### 2.3.4. Đặc tả use case D -- Kiểm duyệt cơ hội

  Thuộc tính       Mô tả
  ---------------- --------------------------------------------------
  Mã use case      UC-04
  Tác nhân chính   Admin
  Mục tiêu         Đảm bảo cơ hội được kiểm tra trước khi công khai
  Tiền điều kiện   Admin đã đăng nhập và có quyền kiểm duyệt
  Hậu điều kiện    Cơ hội chuyển sang Published hoặc Rejected

**Luồng chính** 1. Admin mở danh sách chờ duyệt. 2. Hệ thống hiển thị
thông tin cơ hội, tổ chức và các cảnh báo (nếu có). 3. Admin kiểm tra
nội dung, liên kết, thời gian và thông tin tổ chức. 4. Admin chọn phê
duyệt hoặc từ chối. 5. Nếu từ chối, admin nhập lý do. 6. Hệ thống lưu
quyết định, người thực hiện và thời điểm. 7. Nếu được duyệt, cơ hội xuất
hiện trong danh sách công khai.

AI chỉ cung cấp tín hiệu hỗ trợ như nhãn lĩnh vực dự đoán hoặc cảnh báo
tương đồng. Admin phải tự xem xét trước khi ra quyết định.

## 2.4. Yêu cầu phi chức năng

  -----------------------------------------------------------------------
  Nhóm                                Yêu cầu
  ----------------------------------- -----------------------------------
  Hiệu năng                           Các thao tác danh sách và chi tiết
                                      cần phản hồi trong thời gian phù
                                      hợp với ứng dụng di động; mục tiêu
                                      kiểm thử ban đầu dưới 3 giây với dữ
                                      liệu demo và mạng ổn định

  Khả dụng                            Giao diện hỗ trợ điện thoại; trạng
                                      thái tải, lỗi và dữ liệu rỗng được
                                      thể hiện rõ

  Bảo mật                             Xác thực người dùng, phân quyền
                                      admin, kiểm tra quyền truy cập ở
                                      backend/database

  Quyền riêng tư                      Chỉ thu thập thông tin cần thiết;
                                      người dùng có thể chỉnh sửa hoặc
                                      xóa thông tin hồ sơ theo chính sách

  Toàn vẹn dữ liệu                    Kiểm tra dữ liệu bắt buộc, thời
                                      gian, URL, trạng thái và quan hệ
                                      khóa ngoại

  Tin cậy                             Chỉ công khai cơ hội đã qua kiểm
                                      duyệt; cơ hội hết hạn phải được
                                      đánh dấu

  Khả năng bảo trì                    Tách giao diện, nghiệp vụ, truy cập
                                      dữ liệu và mô-đun AI

  Khả năng mở rộng                    Có thể bổ sung trường hồ sơ, danh
                                      mục và thuật toán xếp hạng mà không
                                      viết lại toàn bộ ứng dụng

  Khả năng giải thích AI              Điểm gợi ý phải có các thành phần
                                      có thể truy vết; không trình bày
                                      điểm như một kết luận tuyệt đối

  Công bằng                           Không dùng thuộc tính nhạy cảm để
                                      xếp hạng; tránh ưu tiên người dùng
                                      dựa trên giới tính, dân tộc, tôn
                                      giáo hoặc các đặc điểm nhạy cảm

  Khả năng phục hồi                   Nếu dịch vụ AI lỗi, chức năng khám
                                      phá và lọc thông thường vẫn hoạt
                                      động
  -----------------------------------------------------------------------

Các ngưỡng hiệu năng là mục tiêu kiểm thử dự kiến. Báo cáo cuối cùng cần
ghi nhận cấu hình thiết bị, môi trường, số lượng bản ghi và kết quả đo
thực tế.

------------------------------------------------------------------------

# CHƯƠNG 3. NỀN TẢNG LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG

## 3.1. Hệ thống thông tin và kiến trúc Client--Server

Mô hình Client--Server phân chia hệ thống thành phía khách (client) và
phía dịch vụ (server). Client đảm nhiệm hiển thị giao diện và tương tác;
server xử lý nghiệp vụ, xác thực, phân quyền và truy cập dữ liệu.

Trong Volunteer Connect: - Flutter là ứng dụng phía client. - Supabase
cung cấp các dịch vụ backend như PostgreSQL, Auth, Storage và API. -
Mô-đun AI có thể được triển khai như một dịch vụ riêng hoặc một thành
phần backend độc lập.

## 3.2. Cơ sở dữ liệu quan hệ

Cơ sở dữ liệu quan hệ tổ chức dữ liệu thành các bảng có quan hệ với
nhau. Các khái niệm được sử dụng gồm: - Khóa chính (Primary Key). - Khóa
ngoại (Foreign Key). - Ràng buộc duy nhất (Unique Constraint). - Ràng
buộc kiểm tra (Check Constraint). - Chuẩn hóa dữ liệu và giao dịch.

PostgreSQL được lựa chọn vì phù hợp với dữ liệu có cấu trúc như người
dùng, tổ chức, cơ hội, danh mục và báo cáo.

## 3.3. Xác thực và phân quyền

Xác thực (Authentication) xác định người dùng là ai; phân quyền
(Authorization) xác định người dùng được phép thực hiện hành động nào.

Hệ thống dự kiến sử dụng Supabase Auth và Row Level Security (RLS). Các
quy tắc cần bảo đảm: - Người dùng chỉ sửa hồ sơ của mình. - Người gửi
chỉ quản lý dữ liệu thuộc phạm vi được cấp quyền. - Chỉ admin được phê
duyệt hoặc từ chối cơ hội. - Dữ liệu chờ duyệt không xuất hiện trong
truy vấn công khai. - Không đưa khóa bí mật hoặc quyền quản trị vào ứng
dụng client.

## 3.4. Trí tuệ nhân tạo và học máy

### 3.4.1. Phân biệt AI sinh nội dung và AI dự đoán

AI sinh nội dung tạo ra dữ liệu mới như văn bản, hình ảnh hoặc âm thanh.
Đề tài không lựa chọn hướng này vì nhu cầu cốt lõi không phải tạo nội
dung mà là tìm kiếm và xếp hạng dữ liệu đã có.

Volunteer Connect sử dụng AI dự đoán và hệ thống gợi ý: - Biểu diễn văn
bản thành vector. - Tính độ tương đồng. - Phân loại dữ liệu. - Xếp hạng
cơ hội. - Phát hiện các bản ghi có khả năng trùng lặp.

### 3.4.2. Vector embedding

Embedding là phép ánh xạ dữ liệu, chẳng hạn văn bản, thành vector số
trong không gian nhiều chiều. Những nội dung có ý nghĩa gần nhau có xu
hướng có vector gần nhau hơn theo một độ đo phù hợp.

Với văn bản tiếng Việt, nhóm cần lựa chọn mô hình embedding hỗ trợ đa
ngôn ngữ hoặc tiếng Việt và kiểm thử trên dữ liệu thực tế. Không nên mặc
định mọi mô hình tiếng Anh đều hoạt động tốt với tiếng Việt.

### 3.4.3. Cosine similarity

Cosine similarity đo độ tương đồng về hướng giữa hai vector:

\[ cos(A,B)=`\frac{A\cdot B}{\|A\|\|B\|}`{=tex} \]

Giá trị thường nằm trong \[-1, 1\], tùy loại embedding và cách chuẩn
hóa. Khi vector đã được chuẩn hóa L2, tích vô hướng có thể được dùng để
tính cosine similarity hiệu quả.

Trong đề tài, cosine similarity được dùng để so sánh phần mô tả sở thích
của tình nguyện viên với nội dung cơ hội.

### 3.4.4. Content-based recommendation

Hệ thống gợi ý dựa trên nội dung đề xuất đối tượng có đặc điểm tương
đồng với sở thích hoặc hồ sơ của người dùng.

Ưu điểm: - Có thể hoạt động khi chưa có nhiều lịch sử tương tác. - Không
cần dữ liệu cộng đồng lớn như collaborative filtering. - Có thể giải
thích dựa trên thuộc tính và nội dung tương đồng.

Hạn chế: - Có thể gợi ý các cơ hội quá giống nhau. - Chất lượng phụ
thuộc vào độ đầy đủ và chính xác của hồ sơ. - Có thể bỏ lỡ những cơ hội
mới nếu dữ liệu mô tả nghèo nàn.

Vì nền tảng ở giai đoạn đầu chưa có đủ lịch sử tương tác, content-based
recommendation là lựa chọn phù hợp hơn collaborative filtering.

### 3.4.5. Phân loại văn bản

Phân loại văn bản gán một hoặc nhiều nhãn cho văn bản dựa trên nội dung.
Có thể sử dụng TF-IDF kết hợp Logistic Regression làm baseline vì: - Dễ
huấn luyện và triển khai. - Chi phí tính toán thấp. - Có thể đánh giá
bằng Precision, Recall và F1-score. - Phù hợp khi số lượng nhãn và dữ
liệu huấn luyện còn hạn chế.

Nếu dữ liệu đủ lớn, có thể thử nghiệm mô hình Transformer đã huấn luyện
trước. Mô hình phải được đánh giá trên tập kiểm thử độc lập.

### 3.4.6. Đánh giá hệ thống gợi ý

Các chỉ số có thể sử dụng: - **Precision@K:** tỷ lệ cơ hội phù hợp trong
K kết quả đầu. - **Recall@K:** tỷ lệ cơ hội phù hợp được tìm thấy trong
K kết quả đầu. - **NDCG@K:** đánh giá chất lượng thứ tự xếp hạng, có xét
mức độ liên quan. - **Coverage:** tỷ lệ cơ hội trong hệ thống có khả
năng được gợi ý. - **Diversity:** mức độ đa dạng của danh sách gợi ý. -
**CTR (Click-through rate):** tỷ lệ người dùng mở chi tiết sau khi nhìn
thấy gợi ý, nếu có đủ dữ liệu sử dụng.

Khi chưa có nhãn đánh giá hoặc dữ liệu tương tác đủ lớn, cần thực hiện
đánh giá thủ công với bộ tình huống được xây dựng rõ ràng. Không tuyên
bố mô hình có độ chính xác cao nếu chưa có kết quả thực nghiệm.

## 3.5. Công nghệ dự kiến

  -----------------------------------------------------------------------
  Thành phần              Công nghệ               Vai trò
  ----------------------- ----------------------- -----------------------
  Mobile Frontend         Flutter, Dart           Xây dựng ứng dụng đa
                                                  nền tảng

  UI                      Material 3, Custom      Thiết kế giao diện
                          Widgets                 

  Backend/BaaS            Supabase                API, Auth, Storage và
                                                  quản lý dữ liệu

  Database                PostgreSQL              Lưu trữ dữ liệu quan hệ

  Security                Supabase Auth, RLS      Xác thực và phân quyền

  AI Service              Python                  Tiền xử lý, embedding,
                                                  xếp hạng và phân loại

  ML/NLP                  sentence-transformers   Biểu diễn và phân loại
                          hoặc mô hình embedding  văn bản
                          tương đương;            
                          scikit-learn            

  Vector Search           pgvector hoặc tính toán Lưu trữ/tìm kiếm vector
                          cosine ở dịch vụ AI     khi cần

  Design                  Figma                   Wireframe và thiết kế
                                                  UI

  Version Control         Git, GitHub             Quản lý mã nguồn

  Testing                 Flutter test, pytest,   Kiểm thử ứng dụng và AI
                          kiểm thử API            

  Deployment              Google Play internal    Phát hành bản thử
                          testing / nền tảng phù  nghiệm và backend
                          hợp; Supabase           
  -----------------------------------------------------------------------

**Lưu ý lựa chọn công nghệ:** cần xác nhận khả năng tương thích phiên
bản Flutter, Supabase, thư viện embedding và môi trường triển khai trước
khi chốt. Không nhất thiết phải sử dụng tất cả công nghệ nêu trên trong
bản MVP.

## 3.6. Công nghệ và công cụ phát triển

-   **Flutter:** framework phát triển ứng dụng đa nền tảng bằng Dart.
-   **Supabase:** nền tảng backend cung cấp PostgreSQL, xác thực, lưu
    trữ và API.
-   **PostgreSQL:** hệ quản trị cơ sở dữ liệu quan hệ mã nguồn mở.
-   **Python:** ngôn ngữ triển khai tiền xử lý dữ liệu và mô-đun học
    máy.
-   **scikit-learn:** thư viện học máy phục vụ baseline phân loại và
    đánh giá.
-   **Sentence Transformers:** hệ sinh thái mô hình embedding câu/văn
    bản.
-   **Figma:** công cụ thiết kế giao diện và prototype.
-   **Git/GitHub:** quản lý phiên bản và phối hợp nhóm.

------------------------------------------------------------------------

# CHƯƠNG 4. PHÂN TÍCH THIẾT KẾ, TRIỂN KHAI VÀ ĐÁNH GIÁ HỆ THỐNG

> Chương này là khung thiết kế và triển khai dự kiến. Khi hoàn thành sản
> phẩm, cần cập nhật ảnh giao diện, sơ đồ lớp thực tế, cấu trúc bảng
> cuối cùng, kết quả kiểm thử và số liệu đo được. Không giữ nguyên các
> nội dung "dự kiến" nếu triển khai thực tế đã thay đổi.

## 4.1. Thiết kế kiến trúc

### 4.1.1. Lựa chọn kiến trúc phần mềm

Nhóm lựa chọn kiến trúc **Client--Server kết hợp Backend-as-a-Service và
mô-đun AI tách biệt**.

Lý do: - Phù hợp quy mô đồ án và thời gian phát triển. - Supabase giảm
khối lượng xây dựng các chức năng backend phổ biến. - Flutter cho phép
phát triển ứng dụng trên nhiều nền tảng. - Mô-đun AI được tách khỏi giao
diện để dễ kiểm thử và thay thế mô hình. - Có thể duy trì chức năng tìm
kiếm cơ bản khi dịch vụ AI tạm thời không khả dụng.

Không sử dụng microservices đầy đủ trong giai đoạn đầu vì làm tăng chi
phí triển khai, giám sát và tích hợp. Mô-đun AI có thể là một dịch vụ
Python độc lập nhưng không cần chia toàn bộ hệ thống thành nhiều
microservice.

### 4.1.2. Thiết kế tổng quan

``` mermaid
flowchart TB
    V[Tình nguyện viên]
    O[Đại diện tổ chức]
    A[Admin]

    subgraph APP[Flutter Application]
      UI[Presentation Layer]
      STATE[State Management]
      REPO[Repository / API Client]
    end

    subgraph SB[Supabase Platform]
      AUTH[Supabase Auth]
      API[Supabase API]
      DB[(PostgreSQL)]
      STORE[Supabase Storage]
    end

    subgraph AI[AI Service - Python]
      PRE[Data Preprocessing]
      EMB[Text Embedding]
      MATCH[Hybrid Matching & Ranking]
      CLS[Category Classifier]
      DUP[Duplicate Candidate Detection]
    end

    V --> UI
    O --> UI
    A --> UI
    UI --> STATE
    STATE --> REPO
    REPO --> AUTH
    REPO --> API
    API --> DB
    API --> STORE
    REPO --> PRE
    PRE --> EMB
    EMB --> MATCH
    PRE --> CLS
    EMB --> DUP
    MATCH --> REPO
    CLS --> REPO
    DUP --> REPO
```

**Mô tả các thành phần**

1.  Presentation Layer: hiển thị màn hình, nhận thao tác và quản lý
    trạng thái giao diện.
2.  Repository/API Client: đóng gói thao tác đọc/ghi dữ liệu và gọi dịch
    vụ AI.
3.  Supabase Auth: xác thực người dùng.
4.  PostgreSQL: lưu hồ sơ, tổ chức, cơ hội, danh mục, báo cáo và trạng
    thái kiểm duyệt.
5.  Storage: lưu ảnh đại diện hoặc ảnh hoạt động nếu cần.
6.  AI Service: chuẩn hóa dữ liệu, tạo embedding, tính điểm, phân loại
    và phát hiện ứng viên trùng lặp.

**Nguyên tắc bảo mật:** mọi thao tác nhạy cảm phải được kiểm tra ở phía
server hoặc chính sách RLS. Không đặt service-role key trong ứng dụng
Flutter.

### 4.1.3. Thiết kế chi tiết gói

Cấu trúc Flutter tham khảo:

``` text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── utils/
│   └── widgets/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── discovery/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── opportunity/
│   ├── organization/
│   ├── volunteer_profile/
│   ├── recommendations/
│   ├── submission/
│   └── admin/
└── main.dart
```

Cấu trúc AI service tham khảo:

``` text
ai_service/
├── app/
│   ├── main.py
│   ├── routes/
│   │   ├── recommendation.py
│   │   ├── classification.py
│   │   └── similarity.py
│   ├── schemas/
│   └── services/
│       ├── preprocessing.py
│       ├── embedding_service.py
│       ├── matching_service.py
│       ├── ranking_service.py
│       └── classification_service.py
├── models/
├── tests/
├── requirements.txt
└── README.md
```

Cấu trúc trên là đề xuất tổ chức mã nguồn. Có thể điều chỉnh theo thư
viện và cách triển khai thực tế.

## 4.2. Thiết kế chi tiết

### 4.2.1. Thiết kế giao diện

Các màn hình chính dự kiến:

  -----------------------------------------------------------------------
  Màn hình                Thành phần chính        Mục đích
  ----------------------- ----------------------- -----------------------
  Splash/Onboarding       Logo, giới thiệu ngắn   Giới thiệu sản phẩm

  Đăng nhập/Đăng ký       Email, mật khẩu, xác    Quản lý tài khoản
                          thực                    

  Khám phá                Danh sách cơ hội, tìm   Tìm cơ hội tình nguyện
                          kiếm, bộ lọc            

  Chi tiết cơ hội         Mô tả, tổ chức, thời    Đánh giá và đăng ký
                          gian, địa điểm, CTA     

  Gợi ý dành cho bạn      Danh sách xếp hạng,     Khám phá bằng AI
                          điểm phù hợp            

  Hồ sơ tình nguyện viên  Kỹ năng, sở thích, địa  Cá nhân hóa gợi ý
                          điểm, lịch rảnh         

  Hồ sơ tổ chức           Thông tin, trạng thái   Kiểm tra đơn vị
                          xác minh, cơ hội        

  Gửi cơ hội              Biểu mẫu hoạt động      Tiếp nhận dữ liệu

  Quản lý bài gửi         Trạng thái chờ duyệt/đã Theo dõi bài đăng
                          duyệt/từ chối           

  Admin Dashboard         Danh sách chờ duyệt,    Quản trị hệ thống
                          báo cáo                 
  -----------------------------------------------------------------------

**Yêu cầu đối với giao diện gợi ý AI** - Hiển thị điểm phù hợp dưới dạng
phần trăm hoặc thang điểm, kèm chú thích đây là ước lượng của hệ
thống. - Không chỉ hiển thị một con số tổng; cần có các tiêu chí giải
thích. - Cho phép người dùng điều chỉnh hồ sơ và tùy chọn. - Có trạng
thái "Chưa đủ dữ liệu để cá nhân hóa". - Không tạo cảm giác rằng điểm số
là bảo đảm người dùng sẽ được tổ chức tuyển chọn.

**Vị trí chèn ảnh giao diện thực tế** -
`[Hình 4.1 – Màn hình khám phá cơ hội]` -
`[Hình 4.2 – Màn hình chi tiết cơ hội]` -
`[Hình 4.3 – Màn hình hồ sơ tình nguyện viên]` -
`[Hình 4.4 – Màn hình gợi ý cơ hội AI]` -
`[Hình 4.5 – Màn hình quản trị và kiểm duyệt]`

### 4.2.2. Thiết kế lớp

Sơ đồ lớp khái niệm:

``` mermaid
classDiagram
    class User {
      +UUID id
      +String email
      +String role
      +DateTime createdAt
    }

    class VolunteerProfile {
      +UUID userId
      +String bio
      +String location
      +List skills
      +List interests
      +String availability
    }

    class Organization {
      +UUID id
      +String name
      +String description
      +String contact
      +VerificationStatus verificationStatus
    }

    class Opportunity {
      +UUID id
      +UUID organizationId
      +String title
      +String description
      +String location
      +DateTime startTime
      +DateTime endTime
      +String registrationUrl
      +OpportunityStatus status
    }

    class Category {
      +UUID id
      +String name
    }

    class Recommendation {
      +UUID id
      +UUID volunteerId
      +UUID opportunityId
      +Float totalScore
      +JSON scoreBreakdown
      +DateTime generatedAt
    }

    class Report {
      +UUID id
      +UUID opportunityId
      +String reason
      +String status
    }

    User "1" --> "0..1" VolunteerProfile
    Organization "1" --> "0..*" Opportunity
    Category "1" --> "0..*" Opportunity
    VolunteerProfile "1" --> "0..*" Recommendation
    Opportunity "1" --> "0..*" Recommendation
    Opportunity "1" --> "0..*" Report
```

Các lớp/đối tượng AI tham khảo: - `EmbeddingService`: tạo hoặc truy xuất
vector embedding. - `MatchingService`: tính điểm tương đồng ngữ nghĩa và
tiêu chí cấu trúc. - `RankingService`: áp dụng trọng số, bộ lọc và sắp
xếp. - `CategoryClassifier`: dự đoán nhãn lĩnh vực. -
`DuplicateDetector`: tìm các bài đăng có khả năng trùng lặp.

Các thành phần AI nên độc lập với UI và có thể được kiểm thử bằng dữ
liệu đầu vào/đầu ra cố định.

### 4.2.3. Thiết kế cơ sở dữ liệu

#### Bảng users

  Trường       Kiểu dữ liệu tham khảo   Ràng buộc/ý nghĩa
  ------------ ------------------------ ------------------------------------------
  id           UUID                     Khóa chính, liên kết tài khoản Auth
  email        TEXT                     Email tài khoản
  role         TEXT                     volunteer/admin hoặc vai trò được hỗ trợ
  created_at   TIMESTAMPTZ              Thời điểm tạo

#### Bảng volunteer_profiles

  Trường                 Kiểu dữ liệu tham khảo     Ràng buộc/ý nghĩa
  ---------------------- -------------------------- ---------------------------
  user_id                UUID                       PK và FK đến users
  display_name           TEXT                       Tên hiển thị
  bio                    TEXT                       Giới thiệu tùy chọn
  location               TEXT                       Khu vực mong muốn
  skills                 JSONB hoặc bảng liên kết   Kỹ năng
  interests              JSONB hoặc bảng liên kết   Lĩnh vực quan tâm
  availability           JSONB                      Thời gian có thể tham gia
  participation_format   TEXT                       Online/Offline/Hybrid

#### Bảng organizations

  Trường                Kiểu dữ liệu tham khảo   Ràng buộc/ý nghĩa
  --------------------- ------------------------ ---------------------------
  id                    UUID                     Khóa chính
  name                  TEXT                     Tên tổ chức
  description           TEXT                     Giới thiệu
  contact_email         TEXT                     Email liên hệ
  website_url           TEXT                     Website nếu có
  verification_status   TEXT                     pending/verified/rejected
  created_at            TIMESTAMPTZ              Thời điểm tạo

#### Bảng opportunities

  Trường                 Kiểu dữ liệu tham khảo   Ràng buộc/ý nghĩa
  ---------------------- ------------------------ -------------------------------------------
  id                     UUID                     Khóa chính
  organization_id        UUID                     FK đến organizations
  title                  TEXT                     Tên hoạt động
  description            TEXT                     Mô tả
  location               TEXT                     Địa điểm
  start_time             TIMESTAMPTZ              Thời gian bắt đầu
  end_time               TIMESTAMPTZ              Thời gian kết thúc
  category_id            UUID                     FK đến categories
  required_skills        JSONB                    Kỹ năng cần thiết
  participation_format   TEXT                     Hình thức
  registration_url       TEXT                     Liên kết đăng ký
  status                 TEXT                     pending/published/rejected/closed/expired
  created_at             TIMESTAMPTZ              Thời điểm tạo
  updated_at             TIMESTAMPTZ              Thời điểm cập nhật

#### Bảng categories

  Trường        Kiểu dữ liệu tham khảo   Ý nghĩa
  ------------- ------------------------ --------------
  id            UUID                     Khóa chính
  name          TEXT                     Tên lĩnh vực
  description   TEXT                     Mô tả

#### Bảng reports

  Trường           Kiểu dữ liệu tham khảo   Ý nghĩa
  ---------------- ------------------------ ---------------------------
  id               UUID                     Khóa chính
  opportunity_id   UUID                     Cơ hội bị báo cáo
  reporter_id      UUID                     Người gửi báo cáo
  reason           TEXT                     Lý do
  status           TEXT                     pending/resolved/rejected
  created_at       TIMESTAMPTZ              Thời điểm gửi

#### Bảng recommendations

  Trường            Kiểu dữ liệu tham khảo   Ý nghĩa
  ----------------- ------------------------ ----------------------
  id                UUID                     Khóa chính
  volunteer_id      UUID                     Người nhận gợi ý
  opportunity_id    UUID                     Cơ hội được gợi ý
  total_score       REAL                     Điểm tổng
  score_breakdown   JSONB                    Điểm thành phần
  model_version     TEXT                     Phiên bản thuật toán
  generated_at      TIMESTAMPTZ              Thời điểm tạo

#### Bảng opportunity_embeddings (nếu lưu vector trong database)

  Trường           Kiểu dữ liệu tham khảo   Ý nghĩa
  ---------------- ------------------------ -------------------------
  opportunity_id   UUID                     PK/FK đến opportunities
  embedding        VECTOR(n)                Vector mô tả cơ hội
  model_name       TEXT                     Mô hình tạo vector
  updated_at       TIMESTAMPTZ              Thời điểm cập nhật

Kích thước `VECTOR(n)` phải khớp với số chiều thực tế của mô hình
embedding được lựa chọn. Nếu chưa cần tìm kiếm vector ở database, có thể
lưu vector ở dịch vụ AI hoặc chưa triển khai bảng này.

#### Quan hệ dữ liệu

``` mermaid
erDiagram
    USERS ||--o| VOLUNTEER_PROFILES : has
    ORGANIZATIONS ||--o{ OPPORTUNITIES : publishes
    CATEGORIES ||--o{ OPPORTUNITIES : classifies
    VOLUNTEER_PROFILES ||--o{ RECOMMENDATIONS : receives
    OPPORTUNITIES ||--o{ RECOMMENDATIONS : appears_in
    USERS ||--o{ REPORTS : submits
    OPPORTUNITIES ||--o{ REPORTS : receives
    OPPORTUNITIES ||--o| OPPORTUNITY_EMBEDDINGS : represented_by
```

**Lưu ý thiết kế:** nếu một cơ hội có nhiều lĩnh vực hoặc một tình
nguyện viên có nhiều kỹ năng, thiết kế quan hệ nhiều-nhiều bằng các bảng
trung gian như `opportunity_categories`, `volunteer_skills` và
`volunteer_interests` sẽ chặt chẽ hơn việc lưu JSONB. Lựa chọn cuối cùng
phụ thuộc phạm vi và yêu cầu truy vấn.

## 4.3. Xây dựng ứng dụng

### 4.3.1. Thư viện và công cụ sử dụng

  Công cụ/thư viện                                 Phạm vi sử dụng
  ------------------------------------------------ -----------------------------------
  Flutter SDK                                      Phát triển ứng dụng
  Dart                                             Ngôn ngữ lập trình frontend
  Supabase Flutter SDK                             Kết nối Auth, Database và Storage
  PostgreSQL                                       Lưu trữ dữ liệu
  Python                                           Dịch vụ AI
  FastAPI (nếu tách AI service qua HTTP)           Cung cấp API cho mô-đun AI
  sentence-transformers hoặc mô hình tương đương   Tạo embedding
  scikit-learn                                     Phân loại và đánh giá mô hình
  NumPy                                            Tính toán vector
  pytest                                           Kiểm thử dịch vụ AI
  Figma                                            Thiết kế giao diện
  Git/GitHub                                       Quản lý mã nguồn

Chỉ ghi vào báo cáo các thư viện thực tế đã được sử dụng, kèm phiên bản
trong phụ lục môi trường triển khai.

### 4.3.2. Kết quả đạt được

Phần này cần được hoàn thiện sau khi nhóm triển khai xong. Có thể trình
bày theo mẫu:

  ------------------------------------------------------------------------
  Hạng mục          Mục tiêu          Kết quả thực tế    Minh chứng
  ----------------- ----------------- ------------------ -----------------
  Xác thực          Đăng ký/đăng nhập `[Điền kết quả]`   `[Ảnh/test]`

  Khám phá          Danh sách và lọc  `[Điền kết quả]`   `[Ảnh/test]`

  Chi tiết          Hiển thị đầy đủ   `[Điền kết quả]`   `[Ảnh/test]`
                    thông tin                            

  Tổ chức           Hồ sơ và trạng    `[Điền kết quả]`   `[Ảnh/test]`
                    thái xác minh                        

  Đăng cơ hội       Gửi bài chờ duyệt `[Điền kết quả]`   `[Ảnh/test]`

  Kiểm duyệt        Duyệt/từ          `[Điền kết quả]`   `[Ảnh/test]`
                    chối/đóng                            

  AI Matching       Xếp hạng cơ hội   `[Điền kết quả]`   `[Metric/demo]`

  Giải thích AI     Hiển thị tiêu chí `[Điền kết quả]`   `[Ảnh/test]`
                    phù hợp                              
  ------------------------------------------------------------------------

### 4.3.3. Minh họa các chức năng chính

Nên xây dựng kịch bản trình diễn thống nhất:

1.  Mở ứng dụng và truy cập danh sách cơ hội.
2.  Tìm kiếm hoạt động giáo dục tại Hà Nội.
3.  Mở một cơ hội do tổ chức ngoài trường đăng tải.
4.  Xem thông tin tổ chức, trạng thái xác minh và liên kết đăng ký.
5.  Đăng nhập và hoàn thiện hồ sơ kỹ năng/sở thích.
6.  Mở mục gợi ý AI.
7.  Quan sát thứ hạng, điểm phù hợp và các yếu tố giải thích.
8.  Đăng nhập tài khoản tổ chức hoặc sử dụng luồng gửi cơ hội.
9.  Gửi một cơ hội mới.
10. Admin kiểm tra, xem cảnh báo tương đồng nếu có và phê duyệt.
11. Cơ hội được xuất hiện trong danh sách công khai.

**Ảnh minh họa cần bổ sung** - `[Hình 4.6 – Kết quả tìm kiếm cơ hội]` -
`[Hình 4.7 – Điểm phù hợp và lý do gợi ý AI]` -
`[Hình 4.8 – Biểu mẫu gửi cơ hội]` -
`[Hình 4.9 – Màn hình admin kiểm duyệt]`

## 4.4. Kiểm thử

### 4.4.1. Kiểm thử chức năng

  -----------------------------------------------------------------------
  Mã                Chức năng         Dữ liệu/thao tác  Kết quả mong đợi
  ----------------- ----------------- ----------------- -----------------
  TC-01             Đăng nhập         Tài khoản hợp lệ  Đăng nhập thành
                                                        công

  TC-02             Đăng nhập         Mật khẩu sai      Hiển thị lỗi phù
                                                        hợp

  TC-03             Tìm kiếm          Từ khóa tồn tại   Trả về kết quả
                                                        liên quan

  TC-04             Lọc               Chọn lĩnh vực và  Chỉ hiển thị kết
                                      địa điểm          quả thỏa điều
                                                        kiện

  TC-05             Chi tiết          Mở một cơ hội     Hiển thị đủ thông
                                                        tin

  TC-06             Đăng ký ngoài     Nhấn CTA          Mở đúng URL đăng
                                                        ký

  TC-07             Gửi cơ hội        Dữ liệu hợp lệ    Tạo bản ghi
                                                        Pending

  TC-08             Gửi cơ hội        Thiếu trường bắt  Không cho gửi và
                                      buộc              thông báo lỗi

  TC-09             Kiểm duyệt        Admin phê duyệt   Chuyển sang
                                                        Published

  TC-10             Phân quyền        User thường gọi   Bị từ chối
                                      chức năng admin   

  TC-11             Gợi ý AI          Hồ sơ và cơ hội   Trả danh sách xếp
                                      hợp lệ            hạng

  TC-12             AI fallback       Dịch vụ AI không  Tìm kiếm thường
                                      khả dụng          vẫn hoạt động
  -----------------------------------------------------------------------

### 4.4.2. Kiểm thử mô-đun AI

**Kiểm thử tính đúng đắn** - Hồ sơ quan tâm giáo dục phải ưu tiên hợp lý
các cơ hội giáo dục hơn các cơ hội không liên quan, khi các yếu tố khác
tương đương. - Hồ sơ có kỹ năng thiết kế cần nhận được điểm kỹ năng cao
hơn với cơ hội yêu cầu thiết kế so với cơ hội không yêu cầu kỹ năng
này. - Cơ hội đã đóng hoặc hết hạn không được xuất hiện trong danh sách
gợi ý đang hoạt động. - Khi thay đổi địa điểm hoặc thời gian, thứ hạng
phải phản ánh thay đổi đó. - Hai mô tả có ý nghĩa gần nhau nhưng khác từ
khóa vẫn cần được xem xét là có khả năng tương đồng.

**Đánh giá định lượng** - Tạo tập kiểm thử gồm hồ sơ tình nguyện viên
giả lập và danh sách cơ hội. - Gán nhãn mức độ phù hợp bởi người đánh
giá theo tiêu chí được thống nhất. - Tính Precision@K, Recall@K và
NDCG@K. - So sánh phương pháp hybrid với baseline chỉ dùng từ khóa hoặc
chỉ dùng tiêu chí cấu trúc. - Thử nghiệm nhiều bộ trọng số và ghi nhận
kết quả.

  ---------------------------------------------------------------------------
  Phương pháp       Precision@5         Recall@5           NDCG@5 Ghi chú
  ------------ ---------------- ---------------- ---------------- -----------
  Tìm kiếm từ    `[Đo thực tế]`   `[Đo thực tế]`   `[Đo thực tế]` Baseline
  khóa                                                            

  Điểm cấu       `[Đo thực tế]`   `[Đo thực tế]`   `[Đo thực tế]` Không dùng
  trúc                                                            embedding

  Embedding      `[Đo thực tế]`   `[Đo thực tế]`   `[Đo thực tế]` Tương đồng
  similarity                                                      ngữ nghĩa

  Hybrid         `[Đo thực tế]`   `[Đo thực tế]`   `[Đo thực tế]` Phương pháp
  ranking                                                         đề xuất
  ---------------------------------------------------------------------------

Không điền số liệu trước khi thực nghiệm.

### 4.4.3. Kiểm thử bảo mật và quyền riêng tư

-   User thường không thể truy cập chức năng admin.
-   Người dùng không thể sửa hồ sơ của người khác.
-   Cơ hội Pending không hiển thị công khai.
-   URL đăng ký được kiểm tra định dạng và giao thức.
-   Không lưu thông tin nhạy cảm không cần thiết.
-   Không để lộ khóa service-role hoặc thông tin bí mật trong mã nguồn
    client.
-   Kiểm tra RLS với nhiều vai trò tài khoản.

### 4.4.4. Đánh giá người dùng

Thực hiện thử nghiệm với nhóm tình nguyện viên và đại diện tổ chức. Các
tiêu chí: - Người dùng có tìm thấy cơ hội phù hợp không? - Thời gian tìm
được cơ hội có giảm so với cách tìm thủ công không? - Thông tin nào còn
thiếu để ra quyết định? - Lý do gợi ý AI có dễ hiểu không? - Tổ chức có
thể gửi cơ hội mà không cần thay đổi quy trình đăng ký không? - Người
dùng có nhận diện được trạng thái xác minh và giới hạn của trạng thái
này không?

Có thể sử dụng bảng hỏi ngắn và phỏng vấn sau khi sử dụng. Cần báo cáo
số người tham gia, bối cảnh thử nghiệm và hạn chế của mẫu khảo sát.

## 4.5. Triển khai

### 4.5.1. Môi trường triển khai dự kiến

-   Backend/database: Supabase project.
-   Ứng dụng: bản Android thử nghiệm hoặc bản build phù hợp với phạm vi
    đồ án.
-   AI service: máy chủ Python hoặc nền tảng triển khai hỗ trợ Python.
-   Quản lý mã nguồn: GitHub.
-   Thiết kế và tài liệu: Figma và Markdown.

### 4.5.2. Các bước triển khai

1.  Tạo môi trường Supabase và cấu hình database.
2.  Chạy migration tạo bảng, index, constraint và RLS.
3.  Cấu hình Supabase Auth.
4.  Cấu hình biến môi trường cho ứng dụng.
5.  Triển khai AI service và kiểm tra API.
6.  Kết nối Flutter với backend và AI service.
7.  Tạo dữ liệu demo có nguồn và trạng thái rõ ràng.
8.  Build ứng dụng thử nghiệm.
9.  Kiểm tra các luồng chính trên thiết bị thực.
10. Ghi nhận lỗi, hiệu năng và kết quả kiểm thử.

### 4.5.3. Vận hành và giám sát

-   Theo dõi lỗi ứng dụng và lỗi API.
-   Ghi nhận thời điểm cập nhật cơ hội.
-   Có quy trình đóng cơ hội hết hạn.
-   Theo dõi phiên bản mô hình embedding và thuật toán xếp hạng.
-   Lưu log kỹ thuật cần thiết nhưng không ghi dữ liệu cá nhân nhạy cảm.
-   Có phương án tắt AI service mà không làm gián đoạn chức năng khám
    phá cơ bản.

------------------------------------------------------------------------

# CHƯƠNG 5. CÁC GIẢI PHÁP VÀ ĐÓNG GÓP NỔI BẬT

## 5.1. Kết nối xuyên tổ chức thay vì quản lý nội bộ

Volunteer Connect hướng đến người dùng chưa thuộc một mạng lưới tình
nguyện cụ thể. Nền tảng giúp một sinh viên có thể khám phá cơ hội từ
nhiều trường, câu lạc bộ và tổ chức khác nhau.

Giá trị không chỉ nằm ở số lượng bài đăng, mà ở khả năng đưa cơ hội đến
với người vốn khó tiếp cận tổ chức đăng tuyển.

## 5.2. Chuẩn hóa dữ liệu cơ hội

Các bài đăng từ nhiều tổ chức được chuyển về một cấu trúc thống nhất,
gồm: - Tên và mô tả hoạt động. - Lĩnh vực. - Thời gian và địa điểm. - Kỹ
năng và đối tượng phù hợp. - Hình thức tham gia. - Trạng thái tuyển
dụng. - Thông tin tổ chức và liên kết đăng ký.

Chuẩn hóa dữ liệu tạo nền tảng cho tìm kiếm, lọc và các thuật toán gợi
ý.

## 5.3. Hệ thống gợi ý hybrid không sinh nội dung

Điểm nổi bật về kỹ thuật là kết hợp: - Tương đồng ngữ nghĩa từ
embedding. - Độ phù hợp của kỹ năng. - Mức độ phù hợp lĩnh vực. - Địa
điểm và thời gian. - Hình thức tham gia.

Khác với hệ thống chỉ tìm từ khóa, mô hình embedding có khả năng nhận
diện một phần quan hệ ý nghĩa giữa các cách diễn đạt khác nhau. Việc kết
hợp với tiêu chí cấu trúc giúp kết quả không phụ thuộc hoàn toàn vào văn
bản mô tả.

Hệ thống không tạo câu trả lời hoặc nội dung mới. Đầu ra là danh sách
được xếp hạng cùng điểm số và các yếu tố đóng góp.

## 5.4. Khả năng giải thích kết quả AI

Một hệ thống gợi ý có trách nhiệm cần giúp người dùng hiểu vì sao một cơ
hội được đề xuất. Volunteer Connect dự kiến hiển thị: - Mức phù hợp về
lĩnh vực. - Kỹ năng tương thích. - Địa điểm và thời gian. - Độ tương
đồng nội dung.

Điểm tổng không phải lời hứa rằng người dùng chắc chắn được tuyển chọn.
Kết quả chỉ phản ánh mức độ phù hợp theo dữ liệu và trọng số của hệ
thống.

## 5.5. AI hỗ trợ kiểm duyệt, không thay thế con người

Phân loại lĩnh vực và phát hiện nội dung tương tự có thể giảm thao tác
thủ công cho admin. Tuy nhiên, các kết quả này chỉ là cảnh báo hoặc gợi
ý. Quyết định công khai, từ chối hoặc xác minh vẫn do người có thẩm
quyền thực hiện.

Cách thiết kế này hạn chế rủi ro khi dữ liệu huấn luyện chưa đủ lớn hoặc
mô hình đưa ra dự đoán sai.

## 5.6. Tận dụng hệ sinh thái sẵn có

Tổ chức tiếp tục dùng Facebook, Zalo và Google Forms/Microsoft Forms.
Volunteer Connect bổ sung một kênh khám phá, còn quy trình trao đổi và
đăng ký vẫn có thể diễn ra trên công cụ hiện tại.

Điều này giảm chi phí chuyển đổi và rào cản tham gia của tổ chức.

## 5.7. Đóng góp của đề tài

**Đóng góp về sản phẩm** - Một nền tảng tập trung cơ hội tình nguyện
xuyên tổ chức. - Hồ sơ tổ chức và trạng thái xác minh. - Quy trình gửi,
kiểm duyệt và cập nhật cơ hội. - Trải nghiệm khám phá và gợi ý phù hợp
với tình nguyện viên.

**Đóng góp về kỹ thuật** - Ứng dụng mô hình embedding đa ngôn ngữ vào
bài toán đối sánh hồ sơ -- cơ hội. - Kết hợp điểm tương đồng ngữ nghĩa
với tiêu chí có cấu trúc. - Thiết kế kết quả gợi ý có khả năng giải
thích. - Xây dựng cơ chế AI hỗ trợ phân loại và phát hiện ứng viên trùng
lặp.

**Đóng góp xã hội kỳ vọng** - Giảm rào cản tìm kiếm hoạt động tình
nguyện. - Mở rộng khả năng tiếp cận tình nguyện viên cho tổ chức nhỏ. -
Khuyến khích đóng góp dựa trên kỹ năng và thời gian sẵn có. - Tăng khả
năng tiếp cận cơ hội ngoài mạng lưới quen thuộc.

## 5.8. Hạn chế

-   Chất lượng gợi ý phụ thuộc vào độ đầy đủ và chính xác của hồ sơ và
    mô tả cơ hội.
-   Mô hình embedding có thể chưa biểu diễn tốt một số cách diễn đạt đặc
    thù hoặc tiếng lóng.
-   Thiếu lịch sử tương tác khiến chưa thể triển khai collaborative
    filtering hiệu quả.
-   Dữ liệu ban đầu ít có thể gây mất cân bằng giữa các lĩnh vực.
-   Trạng thái xác minh không đồng nghĩa với bảo đảm tuyệt đối về hoạt
    động.
-   Việc cập nhật cơ hội vẫn cần sự hợp tác của tổ chức và admin.
-   Mô hình AI có thể tạo thứ hạng chưa hợp lý; cần có đánh giá định kỳ
    và cơ chế phản hồi.

------------------------------------------------------------------------

# CHƯƠNG 6. KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN

## 6.1. Kết luận

Volunteer Connect được đề xuất nhằm giải quyết vấn đề phân tán thông tin
và hạn chế kết nối xuyên tổ chức trong hoạt động tình nguyện. Hệ thống
tập trung chuẩn hóa cơ hội, hỗ trợ tìm kiếm, lọc, xem thông tin tổ chức
và chuyển người dùng đến kênh đăng ký chính thức.

Điểm mở rộng của đề tài là mô-đun AI gợi ý cơ hội không sinh nội dung.
Bằng cách kết hợp vector embedding, cosine similarity và các tiêu chí có
cấu trúc, hệ thống có thể xếp hạng cơ hội dựa trên mức độ phù hợp với hồ
sơ và tùy chọn của tình nguyện viên. Các chức năng phân loại lĩnh vực và
phát hiện nội dung tương tự có thể hỗ trợ quản trị, nhưng không thay thế
quyết định của con người.

Giá trị thực tế của sản phẩm cần được đánh giá thông qua thử nghiệm với
tình nguyện viên và tổ chức. Các kết luận về hiệu quả, độ chính xác AI
và mức độ chấp nhận chỉ được đưa ra sau khi có dữ liệu kiểm thử và phản
hồi thực tế.

**Khi hoàn thiện báo cáo, bổ sung tại đây:** - Những chức năng đã triển
khai thành công. - Kết quả kiểm thử chức năng và bảo mật. - Kết quả đánh
giá mô-đun AI. - Phản hồi từ người dùng thử nghiệm. - Những mục tiêu
chưa đạt và nguyên nhân.

## 6.2. Hướng phát triển

### Giai đoạn 1 -- Hoàn thiện MVP và kiểm chứng

-   Hoàn thiện trải nghiệm trên thiết bị di động.
-   Bổ sung cơ chế xác minh tổ chức và báo cáo nội dung.
-   Hoàn thiện tìm kiếm, lọc và gợi ý AI.
-   Kết nối các câu lạc bộ và đội nhóm tình nguyện tại Hà Nội.
-   Thử nghiệm pilot trong 4--6 tuần.

**Mục tiêu pilot tham khảo** - Ít nhất 5 tổ chức tham gia. - 15--20 cơ
hội được đăng. - 100--200 lượt truy cập. - Ít nhất 3 tổ chức tiếp cận
được ứng viên mới. - Ít nhất 3 tổ chức muốn tiếp tục sử dụng.

Đây là mục tiêu thử nghiệm, không phải kết quả đã đạt được.

### Giai đoạn 2 -- Mở rộng khả năng kết nối

-   Cho phép tổ chức quản lý hồ sơ và cơ hội của mình.
-   Bổ sung hồ sơ kỹ năng tình nguyện viên chi tiết hơn.
-   Tìm kiếm tình nguyện viên theo kỹ năng và thời gian.
-   Cải thiện thuật toán xếp hạng dựa trên phản hồi thực tế.
-   Bổ sung theo dõi lượt xem và lượt chuyển đến trang đăng ký.
-   Xây dựng dashboard thống kê cho tổ chức.

### Giai đoạn 3 -- Xây dựng hệ sinh thái tình nguyện

-   Kết nối tình nguyện viên theo kỹ năng chuyên môn.
-   Xác nhận và ghi nhận đóng góp với cơ chế xác nhận từ tổ chức.
-   Hồ sơ hoạt động và lịch sử tham gia.
-   Hợp tác giữa nhiều trường đại học và tổ chức xã hội.
-   Báo cáo tác động của hoạt động cộng đồng.
-   Tích hợp lịch cá nhân để hỗ trợ kiểm tra xung đột thời gian nếu
    người dùng đồng ý.

### Hướng phát triển AI

1.  **Cải thiện mô hình embedding tiếng Việt:** đánh giá nhiều mô hình
    đa ngôn ngữ và lựa chọn mô hình phù hợp với dữ liệu tình nguyện.
2.  **Learning-to-rank:** khi có đủ dữ liệu tương tác và nhãn phù hợp,
    huấn luyện mô hình xếp hạng thay cho trọng số thủ công.
3.  **Hybrid recommendation nâng cao:** kết hợp nội dung, hành vi
    lưu/xem/đăng ký và phản hồi của người dùng; chỉ triển khai khi dữ
    liệu đủ lớn và có cơ chế bảo vệ quyền riêng tư.
4.  **Diversity-aware ranking:** tránh việc danh sách chỉ tập trung vào
    một lĩnh vực hoặc một tổ chức.
5.  **Phát hiện trùng lặp nâng cao:** kết hợp độ tương đồng ngữ nghĩa,
    thời gian, địa điểm và tổ chức.
6.  **Đánh giá công bằng:** kiểm tra xem thuật toán có vô tình ưu tiên
    một số nhóm cơ hội hoặc tổ chức do dữ liệu mất cân bằng hay không.

------------------------------------------------------------------------

# TÀI LIỆU THAM KHẢO

> Cần kiểm tra lại phiên bản, ngày truy cập và tính chính xác của các
> tài liệu trước khi nộp báo cáo chính thức.

## A. Nền tảng và sản phẩm tham khảo

1.  GOOD SPOT. https://goodspot.nnsvn.me/
2.  Bền Vững 360° -- Tình Nguyện. https://tinhnguyen.benvung360.com.vn/
3.  iVolunteer Vietnam. https://ivolunteer.vn/
4.  Idealist. https://www.idealist.org/
5.  GivePulse. https://www.givepulse.com/
6.  Catchafire. https://www.catchafire.org/

## B. Tài liệu công nghệ

7.  Flutter Documentation. https://docs.flutter.dev/
8.  Dart Documentation. https://dart.dev/guides
9.  Supabase Documentation. https://supabase.com/docs
10. PostgreSQL Documentation. https://www.postgresql.org/docs/
11. Python Documentation. https://docs.python.org/3/
12. scikit-learn Documentation. https://scikit-learn.org/stable/
13. Sentence Transformers Documentation. https://www.sbert.net/
14. FastAPI Documentation. https://fastapi.tiangolo.com/
15. pgvector. https://github.com/pgvector/pgvector
16. Figma. https://www.figma.com/

## C. Tài liệu nền tảng AI

17. Reimers, N. & Gurevych, I. (2019). *Sentence-BERT: Sentence
    Embeddings using Siamese BERT-Networks*. Proceedings of
    EMNLP-IJCNLP 2019. https://arxiv.org/abs/1908.10084
18. Manning, C. D., Raghavan, P., & Schütze, H. (2008). *Introduction to
    Information Retrieval*. Cambridge University Press.
    https://nlp.stanford.edu/IR-book/
19. Ricci, F., Rokach, L., & Shapira, B. (Eds.). *Recommender Systems
    Handbook*. Springer.
    https://link.springer.com/book/10.1007/978-1-4899-7637-6
20. scikit-learn. *Text feature extraction*.
    https://scikit-learn.org/stable/modules/feature_extraction.html
21. scikit-learn. *Model evaluation: quantifying the quality of
    predictions*.
    https://scikit-learn.org/stable/modules/model_evaluation.html

## D. Tài liệu pháp lý tham khảo

22. Nghị định 147/2024/NĐ-CP về quản lý, cung cấp, sử dụng dịch vụ
    Internet và thông tin trên mạng.
23. Luật Bảo vệ dữ liệu cá nhân số 91/2025/QH15.
24. Nghị định 356/2025/NĐ-CP quy định chi tiết một số điều và biện pháp
    thi hành Luật Bảo vệ dữ liệu cá nhân.

Các văn bản pháp lý cần được đối chiếu với nguồn công báo hoặc cơ sở dữ
liệu pháp luật chính thức, đồng thời rà soát phạm vi áp dụng cụ thể đối
với mô hình sản phẩm trước khi vận hành công khai.

------------------------------------------------------------------------

# PHỤ LỤC

## Phụ lục A. Bộ dữ liệu thử nghiệm AI

Mỗi bản ghi cơ hội nên có tối thiểu: - ID cơ hội. - Tiêu đề và mô tả. -
Lĩnh vực. - Kỹ năng yêu cầu. - Địa điểm. - Thời gian. - Hình thức tham
gia. - Trạng thái. - Nguồn dữ liệu và thời điểm cập nhật.

Mỗi hồ sơ tình nguyện viên thử nghiệm nên có: - ID giả lập. - Lĩnh vực
quan tâm. - Kỹ năng. - Địa điểm mong muốn. - Thời gian có thể tham
gia. - Hình thức tham gia. - Nhãn mức độ phù hợp với từng cơ hội do
người đánh giá gán.

Không đưa dữ liệu cá nhân thật vào tập thử nghiệm nếu chưa có cơ sở xử
lý phù hợp và sự đồng ý cần thiết.

## Phụ lục B. API dự kiến

  ------------------------------------------------------------------------------------
  Method                  Endpoint tham khảo                   Mục đích
  ----------------------- ------------------------------------ -----------------------
  GET                     `/opportunities`                     Lấy danh sách cơ hội

  GET                     `/opportunities/{id}`                Lấy chi tiết cơ hội

  GET                     `/organizations/{id}`                Lấy thông tin tổ chức

  POST                    `/opportunities/submit`              Gửi cơ hội mới

  PATCH                   `/admin/opportunities/{id}/status`   Cập nhật trạng thái
                                                               kiểm duyệt

  GET                     `/recommendations/me`                Lấy gợi ý cho người
                                                               dùng hiện tại

  POST                    `/ai/recommend`                      Tính gợi ý từ hồ sơ và
                                                               danh sách cơ hội

  POST                    `/ai/classify`                       Phân loại lĩnh vực

  POST                    `/ai/similarity-check`               Tìm ứng viên nội dung
                                                               tương tự
  ------------------------------------------------------------------------------------

Các endpoint là thiết kế tham khảo. Nếu sử dụng trực tiếp Supabase
SDK/RPC thay cho backend REST tự xây dựng, cần cập nhật bảng API theo
kiến trúc thực tế.

## Phụ lục C. Công thức và quy ước đánh giá

**Cosine similarity**

\[
cos(A,B)=`\frac{\sum_i A_iB_i}{\sqrt{\sum_i A_i^2}\sqrt{\sum_i B_i^2}}`{=tex}
\]

**Điểm xếp hạng hybrid**

\[
Score=100`\sum`{=tex}*{j=1}\^{m}w_jS_j,`\quad `{=tex}`\sum`{=tex}*{j=1}\^{m}w_j=1
\]

Trong đó `S_j` là điểm thành phần đã chuẩn hóa và `w_j` là trọng số
tương ứng.

**Precision@K**

\[ Precision@K=`\frac{\text{Số kết quả phù hợp trong top K}}{K}`{=tex}
\]

**Recall@K**

\[
Recall@K=`\frac{\text{Số kết quả phù hợp trong top K}}{\text{Tổng số kết quả phù hợp}}`{=tex}
\]

**NDCG@K**

\[ NDCG@K=`\frac{DCG@K}{IDCG@K}`{=tex} \]

Các chỉ số chỉ có ý nghĩa khi định nghĩa rõ thế nào là một cơ hội "phù
hợp", có tập nhãn đánh giá và mô tả quy trình gán nhãn.

## Phụ lục D. Checklist hoàn thiện báo cáo

-   [ ] Cập nhật tên thành viên, giảng viên hướng dẫn và thông tin học
    phần (nếu cần).
-   [ ] Hoàn thiện khảo sát hiện trạng bằng dữ liệu thực tế.
-   [ ] Vẽ lại use case theo đúng chức năng cuối cùng.
-   [ ] Chốt công nghệ và phiên bản thư viện thực tế.
-   [ ] Bổ sung wireframe và ảnh giao diện.
-   [ ] Cập nhật sơ đồ lớp theo mã nguồn.
-   [ ] Cập nhật ERD và SQL migration thực tế.
-   [ ] Bổ sung mô tả API thực tế.
-   [ ] Chạy kiểm thử chức năng, bảo mật và AI.
-   [ ] Điền số liệu đánh giá, không dùng số liệu ước lượng như kết quả.
-   [ ] Ghi rõ hạn chế và các chức năng chưa hoàn thành.
-   [ ] Kiểm tra trích dẫn, tài liệu tham khảo và quy định trình bày của
    đơn vị đào tạo.

------------------------------------------------------------------------

**VOLUNTEER CONNECT**\
*Tìm đúng cơ hội -- Kết nối đúng người -- Lan tỏa giá trị cộng đồng.*