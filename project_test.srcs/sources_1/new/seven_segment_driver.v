`timescale 1ns / 1ps

module seven_segment_driver(
    input wire [6:0] number_led1, // Số cần hiển thị cho cụm LED 1 (0-99)
    input wire [6:0] number_led2, // Số cần hiển thị cho cụm LED 2 (0-99)
    
    // Output ra các chân BCD (như trong file constraints của bạn)
    output wire [3:0] seg0_bcd, // LED 2 - Hàng đơn vị
    output wire [3:0] seg1_bcd, // LED 2 - Hàng chục
    output wire [3:0] seg2_bcd, // LED 1 - Hàng đơn vị
    output wire [3:0] seg3_bcd  // LED 1 - Hàng chục
    );

    // Phép toán chia lấy dư (%) và chia lấy nguyên (/) để tách số
    // Ví dụ: số 35 -> Hàng chục = 35/10 = 3, Hàng đơn vị = 35%10 = 5
    
    // Xử lý cho cụm LED 2 (Kết nối với seg0, seg1)
    assign seg0_bcd = number_led2 % 10; //đơn vị
    assign seg1_bcd = number_led2 / 10; //hàng chục

    // Xử lý cho cụm LED 1 (Kết nối với seg2, seg3)
    assign seg2_bcd = number_led1 % 10;
    assign seg3_bcd = number_led1 / 10;

endmodule