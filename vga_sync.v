
//VGA时序控制模块
module vga_sync(clk, rst, VGA_CLK, VGA_BLANK_N, hsync, vsync, pixel_x, pixel_y, video_on);
   input        clk;//时钟
   input        rst;//复位
   output       VGA_CLK;//VGA时钟
   output       VGA_BLANK_N;//VGA控制有效信号
   
   output       hsync;//VGA水平同步信号
   output       vsync;//VGA垂直同步信号
   output [9:0] pixel_x;//图像x坐标
   output [9:0] pixel_y;//图像y坐标
   output       video_on;//图像使能信号
   
   //中间信号定义
   reg          pxl_clk;
   wire         tick;
   
   reg [9:0]    hcount;
   wire         endh;
   
   reg [9:0]    vcount;
   wire         endv;
   assign tick = pxl_clk;//25MHz
   
   //clk 分频为25MHz
   always @(posedge clk or posedge rst)
      if (rst == 1'b1)
         pxl_clk <= 1'b0;
      else 
      begin
         if (pxl_clk == 1'b1)
            pxl_clk <= 1'b0;//2分频得25MHz
         else
            pxl_clk <= 1'b1;
      end
   //1100011111==799，hcount计数到799后endh置1
   assign endh = ((hcount == 10'b1100011111)) ? 1'b1 : 
                 1'b0;
   //hcount计数控制
   always @(posedge clk or posedge rst)
      if (rst == 1'b1)
         hcount <= 10'b0000000000;
      else 
      begin
         if (tick == 1'b1)//25M
         begin
            if (endh == 1'b1)//计数到799
               hcount <= 10'b0000000000;//hcount计数0~799
            else
               hcount <= hcount + 10'b0000000001;
         end
      end
   
   assign hsync = (((~((hcount >= 10'b1010010000 & hcount <= 10'b1011101111))))) ? 1'b1 : 
                  1'b0;//（656，751）输出VGA水平同步信号
   assign endv = (((vcount == 10'b1000001100))) ? 1'b1 : 
                 1'b0;//524，vcount计数到524后endv置1
   
   //vcount计数控制
   always @(posedge clk or posedge rst)
      if (rst == 1'b1)
         vcount <= 10'b0000000000;
      else 
      begin
         if (tick == 1'b1)//25M
         begin
            if (endh == 1'b1)////计数到799
            begin
               if (endv == 1'b1)//计数到524
                  vcount <= 10'b0000000000;//vcount计数0~524
               else
                  vcount <= vcount + 10'b0000000001;
            end
         end
      end
   
   assign vsync = (((~((vcount >= 10'b0111101010 & vcount <= 10'b0111101011))))) ? 1'b1 : 
                  1'b0;//（490，491）输出VGA水平同步信号
   
   assign pixel_x = hcount;//图像x坐标
   assign pixel_y = vcount;//图像y坐标
   
   assign video_on = (((hcount < 10'b1010000000) & (vcount < 10'b0111100000))) ? 1'b1 : 
                     1'b0;//图像使能信号
   
   assign VGA_BLANK_N = (((hcount < 10'b1010000000) & (vcount < 10'b0111100000))) ? 1'b1 : 
                        1'b0;//640,480////VGA控制有效信号
   assign VGA_CLK = pxl_clk;//VGA时钟
   
endmodule




