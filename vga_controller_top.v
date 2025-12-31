
//方块控制游戏
module vga_controller_top(clk_50M,start_btn_n,pause_btn_n, rst, btn_0_in, btn_1_in, hsync, vsync, rgb,LED);
   input         clk_50M;//时钟
   input         rst;//复位（低电平）
	input         start_btn_n;//开始按键
	input         pause_btn_n;//暂停按键
   input         btn_0_in;//按键
   input         btn_1_in;//按键
   output        hsync;//VGA水平同步信号
   output        vsync;//VGA垂直同步信号

   output [3:0]  LED;//LED信号

   output [11:0] rgb;//RGB信号

   wire        VGA_CLK;//VGA控制时钟
   wire        VGA_BLANK_N;//VGA控制有效信号
   wire          clk;
   wire          video_on;
   wire          rst_s;//高电平复位
   wire [9:0]    pixel_x;
   wire [9:0]    pixel_y;
   wire          btn_0;
   wire          btn_1;
   
   wire [1:0]    btn_up_dowm;
   wire [7:0]    score;
   wire          hsync_buf;
   wire          vsync_buf;
   wire [11:0]   rgb_buf;
   //信号输出
   assign hsync = hsync_buf;
   assign vsync = vsync_buf;
   assign rgb = rgb_buf;
   
   assign clk = clk_50M;
	wire btn_start,btn_pause;
	
	assign LED = ~ score[3:0] ;
	
	
   //复位信号同步模块
   aiso_rst i_aiso_rst(.clk(clk), .reset(rst), .reset_s(rst_s));
   
   //VGA时序控制模块（高电平复位）
   vga_sync i_vga_sync(.clk(clk), .rst(rst_s), .VGA_CLK(VGA_CLK), .VGA_BLANK_N(VGA_BLANK_N), .hsync(hsync_buf), .vsync(vsync_buf), .pixel_x(pixel_x), .pixel_y(pixel_y), .video_on(video_on));
   
   
//按键消抖
key_jitter i0_key_jitter(
     . clkin(clk),
     . key_in(start_btn_n),//输入
	  . key_out(),
	 . key_negedge(btn_start)//消抖后按键下降沿
);

//按键消抖
key_jitter i1_key_jitter(
     . clkin(clk),
     . key_in(pause_btn_n),//输入
	  . key_out(),
	 . key_negedge(btn_pause)//消抖后按键下降沿
);


//按键消抖
key_jitter i2_key_jitter(
     . clkin(clk),
     . key_in(btn_0_in),//输入
	  . key_out(btn_0),
	 . key_negedge()//消抖后按键下降沿
);

//按键消抖
key_jitter i3_key_jitter(
     . clkin(clk),
     . key_in(btn_1_in),//输入
	  . key_out(btn_1),
	 . key_negedge()//消抖后按键下降沿
);


   
   //调用图形控制模块（高电平复位）
   graphic_generator i_graphic_generator(.clk(clk), .rst(rst_s), .btn_start(btn_start), .btn_pause(btn_pause), .btn_0(btn_0), .btn_1(btn_1), .pixel_x(pixel_x), .pixel_y(pixel_y), .video_on(video_on), .score(score), .rgb(rgb_buf));
   

endmodule
