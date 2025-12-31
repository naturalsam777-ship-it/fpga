//图形控制模块
module graphic_generator(clk, rst, btn_start,btn_pause,btn_0,btn_1, pixel_x, pixel_y, video_on, score, rgb);
   
   input         clk;//时钟
   input         rst;//复位
	input btn_start;
	input btn_pause;

   input    btn_0;//按键
   input    btn_1;//按键
   input [9:0]   pixel_x;//x坐标
   input [9:0]   pixel_y;//y坐标
   input         video_on;//图像使能信号
   output [7:0]  score;//分数
   output [11:0] rgb;//RGB信号
   reg [11:0]    rgb;
   
   wire [1:0]   btn;//按键
   assign btn={btn_1,btn_0};
      //中间信号定义
   wire          refr_tick;
   
   wire [9:0]    paddle_x_l;
   wire [9:0]    paddle_x_r;

   reg [9:0]     paddle_x_reg;
   reg [9:0]     paddle_x_next;
  
   wire [9:0]    ball_x_l;
   wire [9:0]    ball_x_r;
   wire [9:0]    ball_y_t;
   wire [9:0]    ball_y_b;
   reg [9:0]     ball_x_reg;
   reg [9:0]     ball_y_reg;
   wire [9:0]    ball_x_next;
   wire [9:0]    ball_y_next;
   reg [9:0]     x_delta_reg;
   reg [9:0]     x_delta_next;
   reg [9:0]     y_delta_reg;
   reg [9:0]     y_delta_next;
   
   wire          wall_on;
   wire          paddle_on;
   wire          ball_on;
   wire [11:0]   wall_rgb;
   wire [11:0]   paddle_rgb;
   wire [11:0]   ball_rgb;
   
   wire          block_on;
   wire [11:0]   block_rgb;
   
   reg [7:0]     score_buf;
   //y坐标481，x坐标0
   assign refr_tick = (((pixel_y == 10'b0111100001) & (pixel_x == 10'b0000000000))) ? 1'b1 : 
                      1'b0;
   assign score = score_buf;//分数
   
   localparam block_0_l=10'd20;//左
   localparam block_0_r=10'd108;//右
   
   localparam block_1_l=10'd149;
   localparam block_1_r=10'd236;

   localparam block_2_l=10'd277;
   localparam block_2_r=10'd364;

   localparam block_3_l=10'd405;
   localparam block_3_r=10'd492;

   localparam block_4_l=10'd533;
   localparam block_4_r=10'd620;
   
   localparam block_high=10'd80;//高
   localparam block_0_b=10'd200;//底
   localparam block_1_b=10'd100;//底
   
   reg block_00_en=0;
   reg block_01_en=0;
   reg block_02_en=0;
   reg block_03_en=0;
   reg block_04_en=0;
   reg block_10_en=0;
   reg block_11_en=0;
   reg block_12_en=0;
   reg block_13_en=0;
   reg block_14_en=0;
   
   reg block_00_display_en=1;
   reg block_01_display_en=1;
   reg block_02_display_en=1;
   reg block_03_display_en=1;
   reg block_04_display_en=1;
   reg block_10_display_en=1;
   reg block_11_display_en=1;
   reg block_12_display_en=1;
   reg block_13_display_en=1;
   reg block_14_display_en=1;   
	
wire CLK25;
wire RESET;	

assign RESET=rst;
assign CLK25=clk;
	
parameter  idle =  2'b00   ,
           s1   =  2'b01   ,
           s2   =  2'b10   ;
			  
reg [1:0] state;
	
////状态转换
  always @(posedge clk or posedge rst)
	if(rst )
		state <= idle   ;//开始
	else case (state)
		idle : if (btn_start==1'b1 )   state <= s1   ;  else  state <= state ;//开始
		s1   : if ((ball_y_t > 465 || score_buf==10))  state <= s2   ;else state <= state     ; //游戏中
		s2   : state <= state    ;//结束
		default   :state <= idle ;
 endcase 	
	
	//控制开始暂停
	reg start;
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		start<=0;
	else if(btn_start)
		start<=1;
	else if(btn_pause)
		start<=0;
	
   //方块位置
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_00_en<=0;
	else if(pixel_x > block_0_l && pixel_x < block_0_r && pixel_y < block_0_b && pixel_y>(block_0_b - block_high))
		block_00_en<=1;
	else
		block_00_en<=0;
		
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_01_en<=0;
	else if(pixel_x > block_1_l && pixel_x < block_1_r && pixel_y < block_0_b && pixel_y>(block_0_b - block_high))
		block_01_en<=1;
	else
		block_01_en<=0;		
 
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_02_en<=0;
	else if(pixel_x > block_2_l && pixel_x < block_2_r && pixel_y < block_0_b && pixel_y>(block_0_b - block_high))
		block_02_en<=1;
	else
		block_02_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_03_en<=0;
	else if(pixel_x > block_3_l && pixel_x < block_3_r && pixel_y < block_0_b && pixel_y>(block_0_b - block_high))
		block_03_en<=1;
	else
		block_03_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_04_en<=0;
	else if(pixel_x > block_4_l && pixel_x < block_4_r && pixel_y < block_0_b && pixel_y>(block_0_b - block_high))
		block_04_en<=1;
	else
		block_04_en<=0;
		
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////		
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_10_en<=0;
	else if(pixel_x > block_0_l && pixel_x < block_0_r && pixel_y < block_1_b && pixel_y>(block_1_b - block_high))
		block_10_en<=1;
	else
		block_10_en<=0;
		
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_11_en<=0;
	else if(pixel_x > block_1_l && pixel_x < block_1_r && pixel_y < block_1_b && pixel_y>(block_1_b - block_high))
		block_11_en<=1;
	else
		block_11_en<=0;		
 
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_12_en<=0;
	else if(pixel_x > block_2_l && pixel_x < block_2_r && pixel_y < block_1_b && pixel_y>(block_1_b - block_high))
		block_12_en<=1;
	else
		block_12_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_13_en<=0;
	else if(pixel_x > block_3_l && pixel_x < block_3_r && pixel_y < block_1_b && pixel_y>(block_1_b - block_high))
		block_13_en<=1;
	else
		block_13_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_14_en<=0;
	else if(pixel_x > block_4_l && pixel_x < block_4_r && pixel_y < block_1_b && pixel_y>(block_1_b - block_high))
		block_14_en<=1;
	else
		block_14_en<=0; 
		
   //绘制方块
   wire block_00_on;
   wire block_01_on;
   wire block_02_on;
   wire block_03_on;
   wire block_04_on;
   wire block_10_on;
   wire block_11_on;
   wire block_12_on;
   wire block_13_on;
   wire block_14_on;   
   assign block_00_on=block_00_en && block_00_display_en;
   assign block_01_on=block_01_en && block_01_display_en;
   assign block_02_on=block_02_en && block_02_display_en;
   assign block_03_on=block_03_en && block_03_display_en;
   assign block_04_on=block_04_en && block_04_display_en;

   assign block_10_on=block_10_en && block_10_display_en;
   assign block_11_on=block_11_en && block_11_display_en;
   assign block_12_on=block_12_en && block_12_display_en;
   assign block_13_on=block_13_en && block_13_display_en;
   assign block_14_on=block_14_en && block_14_display_en;
   
   assign block_on =block_00_on | block_01_on | block_02_on | block_03_on | block_04_on |
					block_10_on | block_11_on | block_12_on | block_13_on | block_14_on ;

   assign block_rgb = 12'b100000001111;//方块的颜色    

	//方块是否显示
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_00_display_en<=1;
	else if(ball_x_r > block_0_l && ball_x_l < block_0_r && ball_y_t < block_0_b && ball_y_b>(block_0_b - block_high))
		block_00_display_en<=0; 
   
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_01_display_en<=1;
	else if(ball_x_r > block_1_l && ball_x_l < block_1_r && ball_y_t < block_0_b && ball_y_b>(block_0_b - block_high))
		block_01_display_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_02_display_en<=1;
	else if(ball_x_r > block_2_l && ball_x_l < block_2_r && ball_y_t < block_0_b && ball_y_b>(block_0_b - block_high))
		block_02_display_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_03_display_en<=1;
	else if(ball_x_r > block_3_l && ball_x_l < block_3_r && ball_y_t < block_0_b && ball_y_b>(block_0_b - block_high))
		block_03_display_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_04_display_en<=1;
	else if(ball_x_r > block_4_l && ball_x_l < block_4_r && ball_y_t < block_0_b && ball_y_b>(block_0_b - block_high))
		block_04_display_en<=0;

//////////////////////////////////////////////////////////////////////////////////////////////////////////

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_10_display_en<=1;
	else if(ball_x_r > block_0_l && ball_x_l < block_0_r && ball_y_t < block_1_b && ball_y_b>(block_1_b - block_high))
		block_10_display_en<=0; 
   
  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_11_display_en<=1;
	else if(ball_x_r > block_1_l && ball_x_l < block_1_r && ball_y_t < block_1_b && ball_y_b>(block_1_b - block_high))
		block_11_display_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_12_display_en<=1;
	else if(ball_x_r > block_2_l && ball_x_l < block_2_r && ball_y_t < block_1_b && ball_y_b>(block_1_b - block_high))
		block_12_display_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_13_display_en<=1;
	else if(ball_x_r > block_3_l && ball_x_l < block_3_r && ball_y_t < block_1_b && ball_y_b>(block_1_b - block_high))
		block_13_display_en<=0;

  always @(posedge clk or posedge rst)
	if (rst == 1'b1)
		block_14_display_en<=1;
	else if(ball_x_r > block_4_l && ball_x_l < block_4_r && ball_y_t < block_1_b && ball_y_b>(block_1_b - block_high))
		block_14_display_en<=0;

   
   always @(posedge clk or posedge rst)
      if (rst == 1'b1)
      begin
		 paddle_x_reg <= 10'b0000000000;
         ball_x_reg <= 10'd0;
         ball_y_reg <= 10'd460;
         x_delta_reg <= 10'b0000000100;
         y_delta_reg <= 10'b0000000100;
      end
      else 
      begin//D触发器缓存信号
		 paddle_x_reg <= paddle_x_next;
         ball_x_reg <= ball_x_next;
         ball_y_reg <= ball_y_next;
         x_delta_reg <= x_delta_next;
         y_delta_reg <= y_delta_next;
      end
   //绘制墙
   assign wall_on = (pixel_x < 10 || pixel_x > 630 || pixel_y > 470) ? 1'b1 : 
                    1'b0; 
					
   assign wall_rgb = 12'b000000001111;//墙的颜色
    
   
   //球拍
   assign paddle_x_l = paddle_x_reg;
   	//控制球拍大小（x坐标）
   assign paddle_x_r = paddle_x_l + 10'b0001010000 ; //80像素

   	//控制球拍的x，y坐标，y坐标4像素，x坐标控制
   assign paddle_on = (((pixel_y >= 460) & (pixel_y <= 463) & (pixel_x >= paddle_x_l) & (pixel_x <= paddle_x_r))) ? 1'b1 : 
                      1'b0;
   
   assign paddle_rgb = 12'b000011110000;//球拍颜色
   
   //按键控制球拍
   always @(paddle_x_reg or refr_tick or btn or paddle_x_l or paddle_x_r or start)
   begin
      paddle_x_next <= paddle_x_reg;
      if (refr_tick == 1'b1)
      begin
         if ((btn[1]) == 1'b1 & (paddle_x_r < 636) && start==1)
            paddle_x_next <= paddle_x_reg + 10'b0000000100;//右移，一次移动4像素
         else if ((btn[0]) == 1'b1 & (paddle_x_l > 4) && start==1)//4
            paddle_x_next <= paddle_x_reg - 10'b0000000100;//左移，一次移动4像素
      end
   end
   
   //弹球控制
   assign ball_x_l = ball_x_reg;//球心坐标
   assign ball_y_t = ball_y_reg;//球心坐标
   assign ball_x_r = ball_x_l + 10'b0000000111;//球外径坐标
   assign ball_y_b = ball_y_t + 10'b0000000111;//球外径坐标
   
   assign ball_on = (((pixel_x >= ball_x_l) & (pixel_x <= ball_x_r) & (pixel_y >= ball_y_t) & (pixel_y <= ball_y_b))) ? 1'b1 : 
                    1'b0;//弹球显示，x坐标和y坐标
   assign ball_rgb = 12'b111100000000;//球颜色
   //扫描完一次全屏后，显示下一次的球坐标
   assign ball_x_next = ((refr_tick == 1'b1) && start) ? ball_x_reg + x_delta_reg : 
                        ball_x_reg;
   assign ball_y_next = ((refr_tick == 1'b1) && start) ? ball_y_reg + y_delta_reg : 
                        ball_y_reg;
   
   
   always @(x_delta_reg or y_delta_reg or ball_y_t or ball_y_b or ball_x_l or ball_x_r or paddle_x_l or paddle_x_r or score_buf)
   begin
      x_delta_next <= x_delta_reg;
      y_delta_next <= y_delta_reg;
	  
      if (ball_y_t < 2)
          y_delta_next <= 10'b0000000001 + score_buf[7:1];//+1
	   else if ((ball_y_b >= 460) & (ball_y_t <= 460) & (ball_x_r >= paddle_x_l) & (ball_x_l <= paddle_x_r))
          y_delta_next <= 10'b1111111111 - score_buf[7:1];//-1
      else if (ball_x_l <= 2)
          x_delta_next <= 10'b0000000001 + score_buf[7:1];//+1
      else if (ball_x_l >= 637)
          x_delta_next <= 10'b1111111111 - score_buf[7:1];//-1
			 
	   else if (ball_y_t > 465 || score_buf==10)begin
          y_delta_next <= 10'b0;//0	
			 x_delta_next <= 10'b0;//0	
			 end
   end
   
   always @(posedge clk or posedge rst)
      if (rst == 1'b1)
         score_buf <= 8'b0;
      else 
      begin
         score_buf <=8'd10 - (block_00_display_en + block_01_display_en + block_02_display_en + block_03_display_en + block_04_display_en
							 +block_10_display_en + block_11_display_en + block_12_display_en + block_13_display_en + block_14_display_en);
      end
   
//

	// 显示器可显示区域
	parameter UP_BOUND = 31;
	parameter DOWN_BOUND = 510;
	parameter LEFT_BOUND = 144;
	parameter RIGHT_BOUND = 783;

	// 屏幕中央9个字符的显示区域game over: 8*63
	parameter over_up_pos = 247;
	parameter over_down_pos = 254;
	parameter over_left_pos = 320 - 32;
	parameter over_right_pos = 382- 32;	

	//game over
	//start

   wire [7:0] game_over [62:0];
	wire [7:0] gamestart [62:0];
	
RAM_set char_g (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_0000),
.col0(game_over[0]),.col1(game_over[1]),.col2(game_over[2]),.col3(game_over[3]),.col4(game_over[4]),.col5(game_over[5]),.col6(game_over[6])
);	
RAM_set char_a (
.clk(CLK25),
.rst(~RESET),
.data(6'b00_1010),
.col0(game_over[7]),.col1(game_over[8]),.col2(game_over[9]),.col3(game_over[10]),.col4(game_over[11]),.col5(game_over[12]),.col6(game_over[13])
);	
RAM_set char_m (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_0110),
.col0(game_over[14]),.col1(game_over[15]),.col2(game_over[16]),.col3(game_over[17]),.col4(game_over[18]),.col5(game_over[19]),.col6(game_over[20])
);	
RAM_set char_e (
.clk(CLK25),
.rst(~RESET),
.data(6'b00_1110),
.col0(game_over[21]),.col1(game_over[22]),.col2(game_over[23]),.col3(game_over[24]),.col4(game_over[25]),.col5(game_over[26]),.col6(game_over[27])
);

RAM_set char_ (
.clk(CLK25),
.rst(~RESET),
.data(6'b11_1110),
.col0(game_over[28]),.col1(game_over[29]),.col2(game_over[30]),.col3(game_over[31]),.col4(game_over[32]),.col5(game_over[33]),.col6(game_over[34])
);	

RAM_set char_o (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_1000),
.col0(game_over[35]),.col1(game_over[36]),.col2(game_over[37]),.col3(game_over[38]),.col4(game_over[39]),.col5(game_over[40]),.col6(game_over[41])
);	
RAM_set char_v (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_1111),
.col0(game_over[42]),.col1(game_over[43]),.col2(game_over[44]),.col3(game_over[45]),.col4(game_over[46]),.col5(game_over[47]),.col6(game_over[48])
);	

RAM_set char_ee (
.clk(CLK25),
.rst(~RESET),
.data(6'b00_1110),
.col0(game_over[49]),.col1(game_over[50]),.col2(game_over[51]),.col3(game_over[52]),.col4(game_over[53]),.col5(game_over[54]),.col6(game_over[55])
);

RAM_set char_r (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_1011),
.col0(game_over[56]),.col1(game_over[57]),.col2(game_over[58]),.col3(game_over[59]),.col4(game_over[60]),.col5(game_over[61]),.col6(game_over[62])
);	

//start
RAM_set char_s (
.clk(CLK25),
.rst(~RESET),
.data(6'b11_1110),
.col0(gamestart[28]),.col1(gamestart[29]),.col2(gamestart[30]),.col3(gamestart[31]),.col4(gamestart[32]),.col5(gamestart[33]),.col6(gamestart[34])
);	

RAM_set char_t (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_1000),
.col0(gamestart[35]),.col1(gamestart[36]),.col2(gamestart[37]),.col3(gamestart[38]),.col4(gamestart[39]),.col5(gamestart[40]),.col6(gamestart[41])
);	
RAM_set char_aa (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_1111),
.col0(gamestart[42]),.col1(gamestart[43]),.col2(gamestart[44]),.col3(gamestart[45]),.col4(gamestart[46]),.col5(gamestart[47]),.col6(gamestart[48])
);	

RAM_set char_rr (
.clk(CLK25),
.rst(~RESET),
.data(6'b00_1110),
.col0(gamestart[49]),.col1(gamestart[50]),.col2(gamestart[51]),.col3(gamestart[52]),.col4(gamestart[53]),.col5(gamestart[54]),.col6(gamestart[55])
);

RAM_set char_tt (
.clk(CLK25),
.rst(~RESET),
.data(6'b01_1011),
.col0(gamestart[56]),.col1(gamestart[57]),.col2(gamestart[58]),.col3(gamestart[59]),.col4(gamestart[60]),.col5(gamestart[61]),.col6(gamestart[62])
);	

assign gamestart[0] =game_over[0];
assign gamestart[1] =game_over[1];
assign gamestart[2] =game_over[2];
assign gamestart[3] =game_over[3];
assign gamestart[4] =game_over[4];
assign gamestart[5] =game_over[5];
assign gamestart[6] =game_over[6];
assign gamestart[7] =game_over[7];
assign gamestart[8] =game_over[8];
assign gamestart[9] =game_over[9];
assign gamestart[10] =game_over[10];
assign gamestart[11] =game_over[11];
assign gamestart[12] =game_over[12];
assign gamestart[13] =game_over[13];
assign gamestart[14] =game_over[14];
assign gamestart[15] =game_over[15];
assign gamestart[16] =game_over[16];
assign gamestart[17] =game_over[17];
assign gamestart[18] =game_over[18];
assign gamestart[19] =game_over[19];
assign gamestart[20] =game_over[20];
assign gamestart[21] =game_over[21];
assign gamestart[22] =game_over[22];
assign gamestart[23] =game_over[23];
assign gamestart[24] =game_over[24];
assign gamestart[25] =game_over[25];
assign gamestart[26] =game_over[26];
assign gamestart[27] =game_over[27];
//	
	
	
    //控制显示
   always @(state or video_on or wall_on or wall_rgb or paddle_on or paddle_rgb or ball_on or ball_rgb or pixel_x or pixel_y or state or block_on or block_rgb)
	if(state==idle)begin//空闲
	 if(pixel_y>=over_up_pos && pixel_y<=over_down_pos && pixel_x>=over_left_pos && pixel_x<=over_right_pos)
		if(gamestart[pixel_x-over_left_pos][pixel_y-over_up_pos])
			rgb <= 12'b111111111111;
		else
			rgb <= 12'b000000000000;	
	 else
		rgb <= 12'b000000000000;
	 end
	else if(state==s1)begin //游戏中
      if (((~(video_on))) == 1'b1)
         rgb <= 12'b000000000000;
      else if (wall_on == 1'b1)
         rgb <= wall_rgb;//显示墙
      else if (paddle_on == 1'b1)
         rgb <= paddle_rgb;//显示球拍
      else if (ball_on == 1'b1)
         rgb <= ball_rgb;//显示球
	   else if(block_on ==1'b1)
			rgb <= block_rgb;//显示方块
      else
         rgb <= 12'b111111111111;
		end
	else begin//结束
	 if(pixel_y>=over_up_pos && pixel_y<=over_down_pos && pixel_x>=over_left_pos && pixel_x<=over_right_pos)
		if(game_over[pixel_x-over_left_pos][pixel_y-over_up_pos])
			rgb <= 12'b111111111111;
		else
			rgb <= 12'b000000000000;	
	 else
		rgb <= 12'b000000000000;
	 end
endmodule
