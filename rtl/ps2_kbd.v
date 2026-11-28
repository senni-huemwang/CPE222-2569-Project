`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module: ps2_kbd
// Description: PS/2 Keyboard receiver for Nexys A7-100T USB-HID port (F4/B2).
//              Decodes Arrow keys (E0 75/72/6B/74), WASD, Space (29), Enter (5A).
//////////////////////////////////////////////////////////////////////////////////
module ps2_kbd (
    input  wire clk,
    input  wire rst,
    input  wire ps2_clk,
    input  wire ps2_data,
    output reg  key_up,
    output reg  key_down,
    output reg  key_left,
    output reg  key_right,
    output reg  key_shoot,
    output reg  key_confirm_rise
);
    // 2-FF synchronizer + 8-sample glitch filter on ps2_clk
    reg [2:0] clk_sync;
    reg [2:0] data_sync;
    reg [7:0] clk_hist;
    reg       ps2_clk_clean, ps2_clk_prev;

    always @(posedge clk) begin
        if (rst) begin
            clk_sync      <= 3'b111;
            data_sync     <= 3'b111;
            clk_hist      <= 8'hFF;
            ps2_clk_clean <= 1'b1;
            ps2_clk_prev  <= 1'b1;
        end else begin
            clk_sync     <= {clk_sync[1:0], ps2_clk};
            data_sync    <= {data_sync[1:0], ps2_data};
            clk_hist     <= {clk_hist[6:0], clk_sync[2]};
            ps2_clk_prev <= ps2_clk_clean;
            if (clk_hist == 8'hFF)      ps2_clk_clean <= 1'b1;
            else if (clk_hist == 8'h00) ps2_clk_clean <= 1'b0;
        end
    end

    wire ps2_fall = ps2_clk_prev & ~ps2_clk_clean;

    // 11-bit PS/2 frame receiver + timeout
    reg [3:0]  bit_cnt;
    reg [10:0] shift_reg;
    reg [19:0] timeout_cnt;

    reg        is_ext;
    reg        is_break;
    reg        k_up_arrow, k_w;
    reg        k_dn_arrow, k_s;
    reg        k_lt_arrow, k_a;
    reg        k_rt_arrow, k_d;
    reg        k_space, k_enter;
    reg        prev_confirm;

    always @(posedge clk) begin
        if (rst) begin
            bit_cnt          <= 4'd0;
            shift_reg        <= 11'd0;
            timeout_cnt      <= 20'd0;
            is_ext           <= 1'b0;
            is_break         <= 1'b0;
            k_up_arrow       <= 1'b0; k_w <= 1'b0;
            k_dn_arrow       <= 1'b0; k_s <= 1'b0;
            k_lt_arrow       <= 1'b0; k_a <= 1'b0;
            k_rt_arrow       <= 1'b0; k_d <= 1'b0;
            k_space          <= 1'b0; k_enter <= 1'b0;
            key_up           <= 1'b0;
            key_down         <= 1'b0;
            key_left         <= 1'b0;
            key_right        <= 1'b0;
            key_shoot        <= 1'b0;
            prev_confirm     <= 1'b0;
            key_confirm_rise <= 1'b0;
        end else begin
            key_up    <= k_up_arrow | k_w;
            key_down  <= k_dn_arrow | k_s;
            key_left  <= k_lt_arrow | k_a;
            key_right <= k_rt_arrow | k_d;
            key_shoot <= k_space    | k_enter;

            prev_confirm     <= (k_space | k_enter);
            key_confirm_rise <= (k_space | k_enter) & ~prev_confirm;

            if (bit_cnt != 4'd0) begin
                if (timeout_cnt >= 20'd800_000) begin // ~10ms @ 80MHz
                    bit_cnt     <= 4'd0;
                    timeout_cnt <= 20'd0;
                end else begin
                    timeout_cnt <= timeout_cnt + 20'd1;
                end
            end else begin
                timeout_cnt <= 20'd0;
            end

            if (ps2_fall) begin
                timeout_cnt <= 20'd0;
                shift_reg   <= {data_sync[2], shift_reg[10:1]};
                if (bit_cnt == 4'd10) begin
                    bit_cnt <= 4'd0;
                    // Valid start=0, stop=1
                    if ((shift_reg[1] == 1'b0) && (data_sync[2] == 1'b1)) begin
                        case (shift_reg[9:2])
                            8'hE0: is_ext   <= 1'b1;
                            8'hF0: is_break <= 1'b1;
                            default: begin
                                if (is_ext) begin
                                    case (shift_reg[9:2])
                                        8'h75: k_up_arrow <= ~is_break; // Up Arrow
                                        8'h72: k_dn_arrow <= ~is_break; // Down Arrow
                                        8'h6B: k_lt_arrow <= ~is_break; // Left Arrow
                                        8'h74: k_rt_arrow <= ~is_break; // Right Arrow
                                        8'h5A: k_enter    <= ~is_break; // Keypad Enter
                                        default: ;
                                    endcase
                                end else begin
                                    case (shift_reg[9:2])
                                        8'h1D: k_w     <= ~is_break; // W
                                        8'h1B: k_s     <= ~is_break; // S
                                        8'h1C: k_a     <= ~is_break; // A
                                        8'h23: k_d     <= ~is_break; // D
                                        8'h29: k_space <= ~is_break; // Space
                                        8'h5A: k_enter <= ~is_break; // Enter
                                        default: ;
                                    endcase
                                end
                                is_ext   <= 1'b0;
                                is_break <= 1'b0;
                            end
                        endcase
                    end
                end else begin
                    bit_cnt <= bit_cnt + 4'd1;
                end
            end
        end
    end

endmodule
