`timescale 1ns / 1ps

module rgb_toggle #(
    parameter integer CYCLES_PER_SEC = 125000000 
)(
    input wire sysclk,
    input wire [1:0] sw,      // SW[0]: Mode, SW[1]: Select
    input wire [1:0] btn,     // BTN[0]: Up, BTN[1]: Down
    
    // Output cho LED RGB
    output wire led4_r, led4_g, led4_b,
    output wire led5_r, led5_g, led5_b,
    
    // Output cho 7-Segment
    output wire [3:0] seg0_bcd,
    output wire [3:0] seg1_bcd,
    output wire [3:0] seg2_bcd,
    output wire [3:0] seg3_bcd
    );

    // --- 1. KHAI BÁO TÍN HIỆU ---
    wire btn0_clean, btn1_clean;
    
    // Lưu trữ thời gian cài đặt (Mặc định: Xanh 3s, Đỏ 5s)
    reg [6:0] set_time_green = 3; 
    reg [6:0] set_time_red   = 5;
    reg [6:0] set_time_yellow = 2; // Cố định 2s

    // Biến đếm thời gian
    reg [31:0] counter = 0;
    
    // Các mốc thời gian (Được tính toán động)
    wire [31:0] TIME_GREEN_END;
    wire [31:0] TIME_YELLOW_END;
    wire [31:0] TIME_RED_END;

    // Tính toán mốc thời gian (Nhân với CYCLES_PER_SEC)
    assign TIME_GREEN_END  = set_time_green * CYCLES_PER_SEC;
    assign TIME_YELLOW_END = (set_time_green + set_time_yellow) * CYCLES_PER_SEC;
    assign TIME_RED_END    = (set_time_green + set_time_yellow + set_time_red) * CYCLES_PER_SEC;

    // --- 2. INSTANTIATE DEBOUNCERS ---
    debounce db0 (.clk(sysclk), .btn_in(btn[0]), .btn_out(btn0_clean)); // Nút Tăng
    debounce db1 (.clk(sysclk), .btn_in(btn[1]), .btn_out(btn1_clean)); // Nút Giảm

    // --- 3. XỬ LÝ LOGIC CHẾ ĐỘ (RUN vs CONFIG) ---
    reg sw0_prev = 0; 
    
    always @(posedge sysclk) begin
        sw0_prev <= sw[0];

        // Nếu chuyển từ Config (1) sang Run (0) -> Reset Counter
        if (sw0_prev == 1 && sw[0] == 0) begin
            counter <= 0;
        end
        
        // --- LOGIC CONFIG MODE (SW[0] = 1) ---
        else if (sw[0] == 1) begin
            counter <= 0; 
            
            if (sw[1] == 0) begin // Chỉnh XANH
                if (btn0_clean && set_time_green < 99) set_time_green <= set_time_green + 1;
                if (btn1_clean && set_time_green > 1)  set_time_green <= set_time_green - 1;
            end else begin        // Chỉnh ĐỎ
                if (btn0_clean && set_time_red < 99)   set_time_red <= set_time_red + 1;
                if (btn1_clean && set_time_red > 1)    set_time_red <= set_time_red - 1;
            end
        end 
        
        // --- LOGIC RUN MODE (SW[0] = 0) ---
        else begin
            if (counter >= TIME_RED_END - 1)
                counter <= 0;
            else
                counter <= counter + 1;
        end
    end

    // --- 4. TÍNH TOÁN HIỂN THỊ (DISPLAY MUX) ---
    reg [6:0] display_num_1; 
    reg [6:0] display_num_2; 
    wire [31:0] current_second_count = counter / CYCLES_PER_SEC;

    always @(*) begin
        if (sw[0] == 1) begin 
            // CONFIG MODE
            if (sw[1] == 0) begin
                display_num_1 = set_time_green; 
                display_num_2 = 10; 
            end else begin
                display_num_1 = set_time_red;
                display_num_2 = 11;
            end
        end else begin
            // RUN MODE
            // LED 5 (Luồng 1)
            if (counter < TIME_GREEN_END) 
                display_num_1 = set_time_green - current_second_count;
            else if (counter < TIME_YELLOW_END)
                display_num_1 = (set_time_green + set_time_yellow) - current_second_count;
            else
                display_num_1 = (set_time_green + set_time_yellow + set_time_red) - current_second_count;

            // LED 4 (Luồng 2)
             if (counter < TIME_YELLOW_END) 
                display_num_2 = (set_time_green + set_time_yellow) - current_second_count;
            else if (counter < (TIME_RED_END - 2*CYCLES_PER_SEC))
                display_num_2 = (TIME_RED_END/CYCLES_PER_SEC - 2) - current_second_count;
            else 
                display_num_2 = (TIME_RED_END/CYCLES_PER_SEC) - current_second_count;
        end
    end

    // --- 5. ĐIỀU KHIỂN LED RGB (ĐÃ SỬA LỖI MULTIPLE DRIVER) ---
    
    // Định nghĩa các giai đoạn (Phases)
    wire phase_1_green  = (counter < TIME_GREEN_END);
    wire phase_1_yellow = (counter >= TIME_GREEN_END) && (counter < TIME_YELLOW_END);
    wire phase_1_red    = (counter >= TIME_YELLOW_END);

    wire phase_2_red    = (counter < TIME_YELLOW_END);
    wire phase_2_green  = (counter >= TIME_YELLOW_END) && (counter < TIME_RED_END - 2*CYCLES_PER_SEC);
    wire phase_2_yellow = (counter >= TIME_RED_END - 2*CYCLES_PER_SEC);

    // Gán tín hiệu ra LED (Chỉ gán 1 lần duy nhất)
    // LED 5 - Luồng 1
    // Vàng = R + G, nên khi phase_1_yellow bật thì cả R và G cùng bật
    assign led5_g = (sw[0]==0) ? (phase_1_green || phase_1_yellow) : 0;
    assign led5_r = (sw[0]==0) ? (phase_1_yellow || phase_1_red)   : 0;
    assign led5_b = 0;

    // LED 4 - Luồng 2
    assign led4_g = (sw[0]==0) ? (phase_2_green || phase_2_yellow) : 0;
    assign led4_r = (sw[0]==0) ? (phase_2_red || phase_2_yellow)   : 0;
    assign led4_b = 0;

    // --- 6. XUẤT RA MÀN HÌNH ---
    seven_segment_driver display_unit (
        .number_led1(display_num_1), 
        .number_led2(display_num_2), 
        .seg0_bcd(seg0_bcd), .seg1_bcd(seg1_bcd), 
        .seg2_bcd(seg2_bcd), .seg3_bcd(seg3_bcd)
    );

endmodule