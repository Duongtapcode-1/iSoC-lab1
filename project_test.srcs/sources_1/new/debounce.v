`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2025 02:01:38 PM
// Design Name: 
// Module Name: debounce
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module debounce(
    input wire clk,       // 125MHz clock
    input wire btn_in,    // Nút nhấn thô (bị nhiễu)
    output reg btn_out    // Nút nhấn sạch (1 xung duy nhất khi nhấn)
    );

    reg [21:0] count = 0;
    reg stable_state = 0;
    reg btn_prev = 0;

    // 1. Lọc nhiễu (Debounce Logic)
    // Chờ tín hiệu ổn định khoảng 20ms (125MHz * 0.02s approx 2.5 triệu)
    always @(posedge clk) begin
        if (btn_in == stable_state) begin
            count <= 0;
        end else begin
            count <= count + 1;
            if (count >= 2500000) begin // ~20ms
                stable_state <= btn_in;
                count <= 0;
            end
        end
    end

    // 2. Tạo xung One-shot (Chỉ phát 1 xung trong 1 chu kỳ clock khi nhấn)
    always @(posedge clk) begin
        btn_prev <= stable_state;
        // Chỉ kích hoạt khi trạng thái chuyển từ 0 lên 1
        btn_out <= stable_state & ~btn_prev; 
    end

endmodule