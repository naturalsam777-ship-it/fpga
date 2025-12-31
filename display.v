//数码管显示模块
module display(score, HEX,HEX1);
   input [7:0]  score;//分数
   output [6:0] HEX;//数码管
	output [6:0]  HEX1;//数码管信号
   reg [6:0]    HEX;
   reg [6:0]    HEX1;
	
	wire [3:0] score_one;
	wire [3:0] score_ten;
	
	assign score_one=score%10;
	assign score_ten=score/10;
	
   always @(score_one)
      case (score_one)
         4'b0000 :
            HEX <= 7'b1000000;//0
         4'b0001 :
            HEX <= 7'b1111001;//1
         4'b0010 :
            HEX <= 7'b0100100;//2
         4'b0011 :
            HEX <= 7'b0110000;//3
         4'b0100 :
            HEX <= 7'b0011001;//4
         4'b0101 :
            HEX <= 7'b0010010;//5
         4'b0110 :
            HEX <= 7'b0000010;//6
         4'b0111 :
            HEX <= 7'b1111000;//7
         4'b1000 :
            HEX <= 7'b0000000;//8
         4'b1001 :
            HEX <= 7'b0010000;//9
         default :
            ;
      endcase

   always @(score_ten)
      case (score_ten)
         4'b0000 :
            HEX1 <= 7'b1000000;//0
         4'b0001 :
            HEX1 <= 7'b1111001;//1
         4'b0010 :
            HEX1 <= 7'b0100100;//2
         4'b0011 :
            HEX1 <= 7'b0110000;//3
         4'b0100 :
            HEX1 <= 7'b0011001;//4
         4'b0101 :
            HEX1 <= 7'b0010010;//5
         4'b0110 :
            HEX1 <= 7'b0000010;//6
         4'b0111 :
            HEX1 <= 7'b1111000;//7
         4'b1000 :
            HEX1 <= 7'b0000000;//8
         4'b1001 :
            HEX1 <= 7'b0010000;//9
         default :
            ;
      endcase		
endmodule
