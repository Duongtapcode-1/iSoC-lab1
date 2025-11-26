`timescale 1ns / 1ps

module rgb_toggle_tb;

    // 1. Khai báo các tín hiệu
    reg sysclk;
    reg [1:0] sw;   // Thêm Switch
    reg [1:0] btn;  // Thêm Button
    
    // Các wire output cho LED RGB
    wire led4_r, led4_g, led4_b;
    wire led5_r, led5_g, led5_b;
    
    // Các wire output cho 7-Segment
    wire [3:0] seg0_bcd, seg1_bcd, seg2_bcd, seg3_bcd;

    // 2. Gọi module (UUT)
    // Lưu ý: Parameter CYCLES_PER_SEC = 10 để mô phỏng cho nhanh
    // (1 giây thực tế = 10 xung clock mô phỏng)
    rgb_toggle #(
        .CYCLES_PER_SEC(10) 
    ) uut (
        .sysclk(sysclk),
        .sw(sw),       // Nối switch
        .btn(btn),     // Nối button
        .led4_r(led4_r), .led4_g(led4_g), .led4_b(led4_b),
        .led5_r(led5_r), .led5_g(led5_g), .led5_b(led5_b),
        .seg0_bcd(seg0_bcd), .seg1_bcd(seg1_bcd), 
        .seg2_bcd(seg2_bcd), .seg3_bcd(seg3_bcd)
    );

    // 3. Tạo xung Clock
    initial begin
        sysclk = 0;
        forever #4 sysclk = ~sysclk; 
    end

    // 4. Kịch bản mô phỏng (Stimulus)
    initial begin
        // Khởi tạo ban đầu
        sw = 2'b00;  // Run Mode (Chế độ chạy bình thường)
        btn = 2'b00; // Không nhấn nút
        
        // Chờ 1 chút để reset
        #100;
        
        // --- Giai đoạn 1: Quan sát hoạt động mặc định ---
        // Với logic mới sửa (Green 3s, Red 5s), và CYCLES_PER_SEC = 10:
        // - Tổng chu kỳ = 100 xung clock
        // - Green (30 xung) -> Yellow (20 xung) -> Red (50 xung)
        
        // Cho chạy hết 2 vòng lặp đèn giao thông để kiểm tra
        #2500; 

        // Lưu ý về mô phỏng nút nhấn (Config Mode):
        // Vì module debounce trong code đợi tới 2,500,000 xung clock (20ms)
        // nên việc mô phỏng nhấn nút ở đây sẽ rất khó (phải chờ rất lâu).
        // Testbench này chủ yếu để kiểm tra đèn có chạy đúng 3s-2s-5s hay không.

        $finish;
    end

endmodule