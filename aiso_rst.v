//复位信号同步模块
module aiso_rst(clk, reset, reset_s);
   
   input   clk;//输入时钟
   input   reset;//输入复位按键
   output  reset_s;//输出同步后的复位按键
 //中间信号定义  
   reg     delay_reg;
   reg     synch_reg;
   
    //D触发器同步 
   always @(posedge clk or negedge reset)
      if (reset == 1'b0)
         delay_reg <= 1'b0;
      else 
         delay_reg <= 1'b1;
   
   	//第二级触发器同步
   always @(posedge clk or negedge reset)
      if (reset == 1'b0)
         synch_reg <= 1'b0;
      else 
         synch_reg <= delay_reg;
   
   assign reset_s = (~(synch_reg));//由于按键按下是低电平，将其取反得到高电平
   
endmodule
