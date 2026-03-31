`timescale 1ns / 1ns

module key_filter(
    input  clk,
    input  rstn,
    input  key,
    output reg key_p,
    output reg key_r,
    output reg key_state     
    );

    reg [1:0]stage;
    parameter MCNT = 1000_000 - 1;

    localparam IDLE = 0;
    localparam P_FILTER = 1;
    localparam WHIT_R = 2;
    localparam R_FILTER = 3;

    reg sync_d0_key;
    reg sync_d1_key;
    reg r_key;
    reg [29:0]counter;

    wire pedge;
    wire nedge;
    wire time_20ms_reached;

    assign time_20ms_reached = (counter == MCNT);

    always @(posedge clk)
        sync_d0_key <= key;

    always @(posedge clk)
        sync_d1_key <= sync_d0_key;

    always @(posedge clk) 
        r_key <= sync_d1_key;
    
    assign pedge = (r_key == 0) && (sync_d1_key == 1);
    assign nedge = (r_key == 1) && (sync_d1_key == 0);

    // always @(posedge clk or negedge rstn) 
    //     if(!rstn)
    //         counter <= 0;
    //     else if((stage == P_FILTER) || (stage == R_FILTER))
    //         counter <= counter + 1'd1;
    //     else
    //         counter <= 0;
                
    always @(posedge clk or negedge rstn) begin
        if(!rstn)begin
            stage <= IDLE;
            key_p <= 0;
            key_r <= 0;
            key_state <= 1;
        end
        else begin
            case (stage)
                IDLE:
                begin
                    key_r <= 0;
                    if(nedge)
                        stage <= P_FILTER;
                end
                
                P_FILTER:
                    if(time_20ms_reached)begin
                        stage <= WHIT_R;
                        key_p <= 1;
                        counter <= 0;
                        key_state <= 0;
                    end
                    else if(pedge)begin
                        stage <= IDLE;
                        counter <= 0;
                    end
                    else begin
                        counter <= counter + 1'd1;
                        stage <= stage;
                    end

                WHIT_R:
                begin
                    key_p <= 0;
                    if(pedge)
                        stage <= R_FILTER;
                end

                R_FILTER:
                    if(time_20ms_reached)begin
                        counter <= 0;
                        stage <= IDLE;
                        key_r <= 1;
                        key_state <= 1;
                    end
                    else if(nedge)begin
                        counter <= 0;
                        stage <= WHIT_R;
                    end
                    else begin
                        counter <= counter + 1'd1;
                        stage <= stage;
                    end
                default: stage <= stage;
            endcase

        end
    end
        
    
endmodule
//基于状态机思维的按键消抖功能
//1、对异步输入信号打拍消除亚稳态
//2、寄存打拍后信号，对比得出上升沿和下降沿标志信号
//3、列出所有状态，编写状态机整体框架
//4、编写各状态之间的跳转方向和跳转条件
//5、编写状态机输出逻辑，在正确时刻为输出信号赋值