//Verilog HDL for "DAC", "LMS" "functional"

module LMS( 
input clk,//digital clk
input rst,
input en,
input [3:0] M,
input [11:0] N,

output signed [16:0] LMSresult1,
output signed [16:0] LMSresult2,
output signed [16:0] LMSresult3,
output signed [16:0] LMSresult4
);
parameter N_bit = 12;
//define e,e_m and w_ideal,w_e,w_e_m
//8 bits data is setted as [7:4]dot[3:0];
// 4 groups;[0] refers to the most important weight.
//e -- error 
reg signed [23:0] e1 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0}; 20/16
reg signed [23:0] e2 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0};
reg signed [23:0] e3 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0};
reg signed [23:0] e4 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0};
//e_m -- modified error
reg signed [23:0] em1 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0}; 24/16
reg signed [23:0] em2 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0};
reg signed [23:0] em3 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0};
reg signed [23:0] em4 [0:11];// = {9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0,9'h0};
//w_ideal
wire [27:0] w_ideal [0:11];
assign w_ideal[0] = 28'h800_0000;
assign w_ideal[1] = 28'h400_0000;
assign w_ideal[2] = 28'h200_0000;
assign w_ideal[3] = 28'h100_0000;
assign w_ideal[4] = 28'h080_0000;
assign w_ideal[5] = 28'h040_0000;
assign w_ideal[6] = 28'h020_0000;
assign w_ideal[7] = 28'h010_0000;
assign w_ideal[8] = 28'h008_0000;
assign w_ideal[9] = 28'h004_0000;
assign w_ideal[10] = 28'h002_0000;
assign w_ideal[11] = 28'h001_0000;
//w_ideal[0] = 8'h80; w_ideal[1] = 8'h40; w_ideal[2] = 8'h20; w_ideal[3] = 8'h10; w_ideal[4] = 8'h08; w_ideal[5] = 8'h04; w_ideal[6] = 8'h02; w_ideal[7] = 8'h01;
//w_e -- estimated weigh of each cap
//12 bits data is setted as [11:4]dot[3:0]; cap_max = 128
reg [27:0] w1 [0:11];// = {12'h800,12'h400,12'h200,12'h100,12'h080,12'h040,12'h020,12'h010}; 28/16
reg [27:0] w2 [0:11];// = {12'h800,12'h400,12'h200,12'h100,12'h080,12'h040,12'h020,12'h010};
reg [27:0] w3 [0:11];// = {12'h800,12'h400,12'h200,12'h100,12'h080,12'h040,12'h020,12'h010};
reg [27:0] w4 [0:11];// = {12'h800,12'h400,12'h200,12'h100,12'h080,12'h040,12'h020,12'h010};
//define output,result,diffrence
//output -- N[i]
reg [11:0] output1;
reg [11:0] output2;
reg [11:0] output3;
reg [11:0] output4;
//result -- N[i]xW[i]
//13 bits data is setted as [12:4]dot[3:0]; total=256
reg signed [31:0] result1; //40/16
reg signed [31:0] result2;
reg signed [31:0] result3;
reg signed [31:0] result4;
//dif -- diffrence of 2 conversion;C42=6
//9 bits data is setted as [8](+-)[7:4]dot[3:0]; given that the difference between 2 outputs won't be over 4bits
reg signed [31:0] sum_e1;
reg signed [31:0] sum_e2;
reg signed [31:0] sum_e3;
reg signed [31:0] sum_e4;
//define cnt in for()
integer i = 0;
integer cnt = 0;
reg [1:0] cnt_w;
parameter ue = 5;
parameter uw = 10;

reg update_em;
reg update_e;
reg compute;

//state
reg [1:0] LMS_st, nLMS_st;
parameter	LMS_ST_IDLE = 0,
					LMS_ST_UPDATE_EM = 1,
					LMS_ST_UPDATE_E = 2,
					LMS_ST_COMPUTE = 3;
always@( LMS_st or M[0] or M[1] or M[2] or M[3] or cnt_w[1] )begin
	nLMS_st <= LMS_st;
	update_em <= 1'b0;
	update_e <= 1'b0;
	compute <= 1'b0;
	case( LMS_st )
		LMS_ST_IDLE: begin
            casex( { en , (M==4'b0001) } )
                2'b0x: begin
					cnt <= 0;
				end
                2'b11: nLMS_st <= LMS_ST_UPDATE_EM;
                default:begin end
            endcase
        end
        LMS_ST_UPDATE_EM: begin
            casex( { en , M } )
                5'b0xxxx: nLMS_st <= LMS_ST_IDLE;
                5'b11111: begin
				    update_em <= 1'b1;
				    nLMS_st <= LMS_ST_UPDATE_E;
                end
                default:begin end
            endcase
        end
        LMS_ST_UPDATE_E: begin
            casex( { en , (cnt==N_bit-1) , M } )
                6'b0x_xxxx: nLMS_st <= LMS_ST_IDLE;
                6'b10_0000: begin
				    cnt <= cnt + 1;
					nLMS_st <= LMS_ST_UPDATE_EM;
                end
                6'b11_0000: begin
				    cnt <= 0;
					update_e <= 1'b1;
					nLMS_st <= LMS_ST_COMPUTE;
				end
				default:begin end
            endcase
        end
        LMS_ST_COMPUTE: begin
			casex( { en , (cnt_w==2'b10) } )
				2'b0x: nLMS_st <= LMS_ST_IDLE;
				2'b10: compute <= 1'b1;
				2'b11: begin
					compute <= 1'b1;
					nLMS_st <= LMS_ST_UPDATE_EM;
				end
			endcase
        end
    endcase
end

always@(posedge clk or negedge rst)begin
    if(!rst)
        LMS_st <= LMS_ST_IDLE;
    else
        LMS_st <= nLMS_st;
end

//update output and result of 4 conversion
//////////////////////////////////////update e and w//////////////////////////////////////
always@(posedge M[0] or posedge M[1] or posedge M[2] or posedge M[3] or negedge rst) begin
if (!rst)begin
    	output1 <= 12'b0;
    	output2 <= 12'b0;
    	output3 <= 12'b0;
    	output4 <= 12'b0;

    	result1 <= 32'b0;
    	result2 <= 32'b0;
    	result3 <= 32'b0;
    	result4 <= 32'b0;

    	sum_e1 <= 32'b0;
    	sum_e2 <= 32'b0;
    	sum_e3 <= 32'b0;
    	sum_e4 <= 32'b0;
end
else begin
	casex( { en , M } )
        5'b0_xxxx:begin
    	output1 <= 12'b0;
    	output2 <= 12'b0;
    	output3 <= 12'b0;
    	output4 <= 12'b0;

    	result1 <= 32'b0;
    	result2 <= 32'b0;
    	result3 <= 32'b0;
    	result4 <= 32'b0;

    	sum_e1 <= 32'b0;
    	sum_e2 <= 32'b0;
    	sum_e3 <= 32'b0;
    	sum_e4 <= 32'b0;
        end
		5'b1_0001:begin
			//update output and result1
   			output1 = N;  
			result1 = 32'b0;
			sum_e1 = 0;
    		for(i=0;i<12;i=i+1)begin
            		if (output1[i])begin
                		result1 = result1 + $signed({36'b0, w1[i]});
						sum_e1 = sum_e1 + e1[i];
					end
            		else begin
                		result1 = result1 - $signed({36'b0, w1[i]});
						sum_e1 = sum_e1 - e1[i];
					end
        	end
		end
		5'b1_0011:begin
			//update output and result2
   			output2 = N;
			result2 = 32'b0;
			sum_e2 = 0;
    		for(i=0;i<12;i=i+1)
        		begin
            		if (output2[i])begin
                		result2 = result2 + $signed({36'b0, w2[i]});
						sum_e2 = sum_e2 + e2[i];
					end
            		else begin
                		result2 = result2 - $signed({36'b0, w2[i]});
						sum_e2 = sum_e2 - e2[i];
					end
        	end
		end
        5'b1_0111:begin
			//update output and tesult3
            output3 = N;
			result3 = 32'b0;
			sum_e3 = 0;
    		for(i=0;i<12;i=i+1)
        		begin
            		if (output3[i])begin
                		result3 = result3 + $signed({36'b0, w3[i]});
						sum_e3 = sum_e3 + e3[i];
					end
            		else begin
                		result3 = result3 - $signed({36'b0, w3[i]});
						sum_e3 = sum_e3 - e3[i];
					end
        	end
		end
        5'b1_1111:begin
            output4 = N;
			result4 = 32'b0;
			sum_e4 = 0;
    		for(i=0;i<12;i=i+1)
        		begin
            		if (output4[i])begin
                		result4 = result4 + $signed({36'b0, w4[i]});
						sum_e4 = sum_e4 + e4[i];
					end
            		else begin
                		result4 = result4 - $signed({36'b0, w4[i]});
						sum_e4 = sum_e4 - e4[i];
					end
        	end
		end
	 default: begin end
    endcase
end
end

wire signed [35:0] sum_result = result1+result2+result3+result4;
wire signed [31:0] result_avg = sum_result[33:2];

wire signed [35:0] sum_e = sum_e1+sum_e2+sum_e3+sum_e4;
wire signed [31:0] sum_e_avg = sum_e[33:2];

wire signed [31:0] dif1 = result1 - result_avg;
wire signed [23:0] term1 = sum_e1 - sum_e_avg;

wire signed [31:0] dif2 = result2 -result_avg;
wire signed [23:0] term2 = sum_e2 - sum_e_avg;

wire signed [31:0] dif3 = result3 - result_avg;
wire signed [23:0] term3 = sum_e3 - sum_e_avg;

wire signed [31:0] dif4 = result4 - result_avg;
wire signed [23:0] term4 = sum_e4 - sum_e_avg;

//update e_m
always@(posedge update_em , negedge rst)
begin
if (!rst)begin
	em1[0] <= 23'b0; em1[1] <= 23'b0; em1[2] <= 23'b0; em1[3] <= 23'b0; em1[4] <= 23'b0; em1[5] <= 23'b0; em1[6] <= 23'b0; em1[7] <= 23'b0; em1[8] <= 23'b0; em1[9] <= 23'b0; em1[10] <= 23'b0; em1[11] <= 23'b0;	
	em2[0] <= 23'b0; em2[1] <= 23'b0; em2[2] <= 23'b0; em2[3] <= 23'b0; em2[4] <= 23'b0; em2[5] <= 23'b0; em2[6] <= 23'b0; em2[7] <= 23'b0; em2[8] <= 23'b0; em2[9] <= 23'b0; em2[10] <= 23'b0; em2[11] <= 23'b0;	
	em3[0] <= 23'b0; em3[1] <= 23'b0; em3[2] <= 23'b0; em3[3] <= 23'b0; em3[4] <= 23'b0; em3[5] <= 23'b0; em3[6] <= 23'b0; em3[7] <= 23'b0; em3[8] <= 23'b0; em3[9] <= 23'b0; em3[10] <= 23'b0; em3[11] <= 23'b0;	
	em4[0] <= 23'b0; em4[1] <= 23'b0; em4[2] <= 23'b0; em4[3] <= 23'b0; em4[4] <= 23'b0; em4[5] <= 23'b0; em4[6] <= 23'b0; em4[7] <= 23'b0; em4[8] <= 23'b0; em4[9] <= 23'b0; em4[10] <= 23'b0; em4[11] <= 23'b0;	
end
else begin
	casex( { en , update_em } )
		2'b0x:begin
	em1[0] <= 23'b0; em1[1] <= 23'b0; em1[2] <= 23'b0; em1[3] <= 23'b0; em1[4] <= 23'b0; em1[5] <= 23'b0; em1[6] <= 23'b0; em1[7] <= 23'b0; em1[8] <= 23'b0; em1[9] <= 23'b0; em1[10] <= 23'b0; em1[11] <= 23'b0;	
	em2[0] <= 23'b0; em2[1] <= 23'b0; em2[2] <= 23'b0; em2[3] <= 23'b0; em2[4] <= 23'b0; em2[5] <= 23'b0; em2[6] <= 23'b0; em2[7] <= 23'b0; em2[8] <= 23'b0; em2[9] <= 23'b0; em2[10] <= 23'b0; em2[11] <= 23'b0;	
	em3[0] <= 23'b0; em3[1] <= 23'b0; em3[2] <= 23'b0; em3[3] <= 23'b0; em3[4] <= 23'b0; em3[5] <= 23'b0; em3[6] <= 23'b0; em3[7] <= 23'b0; em3[8] <= 23'b0; em3[9] <= 23'b0; em3[10] <= 23'b0; em3[11] <= 23'b0;	
	em4[0] <= 23'b0; em4[1] <= 23'b0; em4[2] <= 23'b0; em4[3] <= 23'b0; em4[4] <= 23'b0; em4[5] <= 23'b0; em4[6] <= 23'b0; em4[7] <= 23'b0; em4[8] <= 23'b0; em4[9] <= 23'b0; em4[10] <= 23'b0; em4[11] <= 23'b0;	
		end
        2'b11:begin
				em1[cnt] <= e_m( output1[cnt] , e1[cnt]  , dif1 , term1 );
				em2[cnt] <= e_m( output2[cnt] , e2[cnt]  , dif2 , term2 );
				em3[cnt] <= e_m( output3[cnt] , e3[cnt]  , dif3 , term3 );
				em4[cnt] <= e_m( output4[cnt] , e4[cnt]  , dif4 , term4 );
		end
        default:begin end
    endcase
end
end

//update e
always@(posedge update_e , negedge rst)begin
if(!rst)begin
	e1[0] <= 23'b0; e1[1] <= 23'b0; e1[2] <= 23'b0; e1[3] <= 23'b0; e1[4] <= 23'b0; e1[5] <= 23'b0; e1[6] <= 23'b0; e1[7] <= 23'b0; e1[8] <= 23'b0; e1[9] <= 23'b0; e1[10] <= 23'b0; e1[11] <= 23'b0;
	e2[0] <= 23'b0; e2[1] <= 23'b0; e2[2] <= 23'b0; e2[3] <= 23'b0; e2[4] <= 23'b0; e2[5] <= 23'b0; e2[6] <= 23'b0; e2[7] <= 23'b0; e2[8] <= 23'b0; e2[9] <= 23'b0; e2[10] <= 23'b0; e2[11] <= 23'b0;
	e3[0] <= 23'b0; e3[1] <= 23'b0; e3[2] <= 23'b0; e3[3] <= 23'b0; e3[4] <= 23'b0; e3[5] <= 23'b0; e3[6] <= 23'b0; e3[7] <= 23'b0; e3[8] <= 23'b0; e3[9] <= 23'b0; e3[10] <= 23'b0; e3[11] <= 23'b0;
	e4[0] <= 23'b0; e4[1] <= 23'b0; e4[2] <= 23'b0; e4[3] <= 23'b0; e4[4] <= 23'b0; e4[5] <= 23'b0; e4[6] <= 23'b0; e4[7] <= 23'b0; e4[8] <= 23'b0; e4[9] <= 23'b0; e4[10] <= 23'b0; e4[11] <= 23'b0;
end
else begin
	casex( {en , update_e} )
		2'b0x:begin
					e1[0] <= 23'b0; e1[1] <= 23'b0; e1[2] <= 23'b0; e1[3] <= 23'b0; e1[4] <= 23'b0; e1[5] <= 23'b0; e1[6] <= 23'b0; e1[7] <= 23'b0; e1[8] <= 23'b0; e1[9] <= 23'b0; e1[10] <= 23'b0; e1[11] <= 23'b0;
					e2[0] <= 23'b0; e2[1] <= 23'b0; e2[2] <= 23'b0; e2[3] <= 23'b0; e2[4] <= 23'b0; e2[5] <= 23'b0; e2[6] <= 23'b0; e2[7] <= 23'b0; e2[8] <= 23'b0; e2[9] <= 23'b0; e2[10] <= 23'b0; e2[11] <= 23'b0;
					e3[0] <= 23'b0; e3[1] <= 23'b0; e3[2] <= 23'b0; e3[3] <= 23'b0; e3[4] <= 23'b0; e3[5] <= 23'b0; e3[6] <= 23'b0; e3[7] <= 23'b0; e3[8] <= 23'b0; e3[9] <= 23'b0; e3[10] <= 23'b0; e3[11] <= 23'b0;
					e4[0] <= 23'b0; e4[1] <= 23'b0; e4[2] <= 23'b0; e4[3] <= 23'b0; e4[4] <= 23'b0; e4[5] <= 23'b0; e4[6] <= 23'b0; e4[7] <= 23'b0; e4[8] <= 23'b0; e4[9] <= 23'b0; e4[10] <= 23'b0; e4[11] <= 23'b0;
		end
		2'b11:begin
			for(i=0;i<12;i=i+1)begin
				e1[i] <= e1[i] - $signed(e1[i][23:ue]) + $signed(em1[i][23:ue]);
				e2[i] <= e2[i] - $signed(e2[i][23:ue]) + $signed(em2[i][23:ue]);
				e3[i] <= e3[i] - $signed(e3[i][23:ue]) + $signed(em3[i][23:ue]);
				e4[i] <= e4[i] - $signed(e4[i][23:ue]) + $signed(em4[i][23:ue]);
			end
		end
		default:begin end
	endcase
end
end

//compute w
always@(posedge clk , negedge rst)begin
if(!rst)begin
	cnt_w <= 2'b0;
	w1[0] <= w_ideal[0]; w1[1] <= w_ideal[1]; w1[2] <= w_ideal[2]; w1[3] <= w_ideal[3]; w1[4] <= w_ideal[4]; w1[5] <= w_ideal[5]; w1[6] <= w_ideal[6]; w1[7] <= w_ideal[7]; w1[8] <= w_ideal[8]; w1[9] <= w_ideal[9]; w1[10] <= w_ideal[10]; w1[11] <= w_ideal[11]; 
	w2[0] <= w_ideal[0]; w2[1] <= w_ideal[1]; w2[2] <= w_ideal[2]; w2[3] <= w_ideal[3]; w2[4] <= w_ideal[4]; w2[5] <= w_ideal[5]; w2[6] <= w_ideal[6]; w2[7] <= w_ideal[7]; w2[8] <= w_ideal[8]; w2[9] <= w_ideal[9]; w2[10] <= w_ideal[10]; w2[11] <= w_ideal[11]; 
	w3[0] <= w_ideal[0]; w3[1] <= w_ideal[1]; w3[2] <= w_ideal[2]; w3[3] <= w_ideal[3]; w3[4] <= w_ideal[4]; w3[5] <= w_ideal[5]; w3[6] <= w_ideal[6]; w3[7] <= w_ideal[7]; w3[8] <= w_ideal[8]; w3[9] <= w_ideal[9]; w3[10] <= w_ideal[10]; w3[11] <= w_ideal[11]; 
	w4[0] <= w_ideal[0]; w4[1] <= w_ideal[1]; w4[2] <= w_ideal[2]; w4[3] <= w_ideal[3]; w4[4] <= w_ideal[4]; w4[5] <= w_ideal[5]; w4[6] <= w_ideal[6]; w4[7] <= w_ideal[7]; w4[8] <= w_ideal[8]; w4[9] <= w_ideal[9]; w4[10] <= w_ideal[10]; w4[11] <= w_ideal[11]; 
end
else begin
	casex( {en , compute ,  cnt_w[1:0] } )
		4'b0x_xx:begin
					cnt_w <= 2'b0;
					w1[0] <= w_ideal[0]; w1[1] <= w_ideal[1]; w1[2] <= w_ideal[2]; w1[3] <= w_ideal[3]; w1[4] <= w_ideal[4]; w1[5] <= w_ideal[5]; w1[6] <= w_ideal[6]; w1[7] <= w_ideal[7]; w1[8] <= w_ideal[8]; w1[9] <= w_ideal[9]; w1[10] <= w_ideal[10]; w1[11] <= w_ideal[11]; 
					w2[0] <= w_ideal[0]; w2[1] <= w_ideal[1]; w2[2] <= w_ideal[2]; w2[3] <= w_ideal[3]; w2[4] <= w_ideal[4]; w2[5] <= w_ideal[5]; w2[6] <= w_ideal[6]; w2[7] <= w_ideal[7]; w2[8] <= w_ideal[8]; w2[9] <= w_ideal[9]; w2[10] <= w_ideal[10]; w2[11] <= w_ideal[11]; 
					w3[0] <= w_ideal[0]; w3[1] <= w_ideal[1]; w3[2] <= w_ideal[2]; w3[3] <= w_ideal[3]; w3[4] <= w_ideal[4]; w3[5] <= w_ideal[5]; w3[6] <= w_ideal[6]; w3[7] <= w_ideal[7]; w3[8] <= w_ideal[8]; w3[9] <= w_ideal[9]; w3[10] <= w_ideal[10]; w3[11] <= w_ideal[11]; 
					w4[0] <= w_ideal[0]; w4[1] <= w_ideal[1]; w4[2] <= w_ideal[2]; w4[3] <= w_ideal[3]; w4[4] <= w_ideal[4]; w4[5] <= w_ideal[5]; w4[6] <= w_ideal[6]; w4[7] <= w_ideal[7]; w4[8] <= w_ideal[8]; w4[9] <= w_ideal[9]; w4[10] <= w_ideal[10]; w4[11] <= w_ideal[11];
		end
		4'b11_00:begin
			for(i=0;i<12;i=i+1)begin
			w1[i] <= w1[i] - $signed({{14{e1[i][23]}},e1[i][23:uw]}); 
			w2[i] <= w2[i] - $signed({{14{e2[i][23]}},e2[i][23:uw]});
			w3[i] <= w3[i] - $signed({{14{e3[i][23]}},e3[i][23:uw]});
			w4[i] <= w4[i] - $signed({{14{e4[i][23]}},e4[i][23:uw]});
			cnt_w <= 2'b01;
			end
		end
		4'b11_01:begin
			w1[0] <= MSB_new( w1[0] , w3[1] , w3[2] , w3[3] , w3[4] , w3[5] , w3[6] , w3[7] , w3[8] , w3[9] , w3[10] , w3[11] );
			w2[0] <= MSB_new( w2[0] , w4[1] , w4[2] , w4[3] , w4[4] , w4[5] , w4[6] , w4[7] , w4[8] , w4[9] , w4[10] , w4[11] );
			w3[0] <= MSB_new( w3[0] , w1[1] , w1[2] , w1[3] , w1[4] , w1[5] , w1[6] , w1[7] , w1[8] , w1[9] , w1[10] , w1[11] );
			w4[0] <= MSB_new( w4[0] , w2[1] , w2[2] , w2[3] , w2[4] , w2[5] , w2[6] , w2[7] , w2[8] , w2[9] , w2[10] , w2[11] );
			w1[1] <= MSB_1_new( w1[1] , w4[2] , w4[3] , w4[4] , w4[5] , w4[6] , w4[7] , w4[8] , w4[9] , w4[10] , w4[11] );
			w2[1] <= MSB_1_new( w2[1] , w1[2] , w1[3] , w1[4] , w1[5] , w1[6] , w1[7] , w1[8] , w1[9] , w1[10] , w1[11] );
			w3[1] <= MSB_1_new( w3[1] , w2[2] , w2[3] , w2[4] , w2[5] , w2[6] , w2[7] , w2[8] , w2[9] , w2[10] , w2[11] );
			w4[1] <= MSB_1_new( w4[1] , w3[2] , w3[3] , w3[4] , w3[5] , w3[6] , w3[7] , w3[8] , w3[9] , w3[10] , w3[11] );
			cnt_w <= 2'b10;
		end
		4'b11_10:begin
			w1[0] <= MSB_new( w1[0] , w4[1] , w2[2] , w2[3] , w2[4] , w2[5] , w2[6] , w2[7] , w2[8] , w2[9] , w2[10] , w2[11] );
			w2[0] <= MSB_new( w2[0] , w1[1] , w3[2] , w3[3] , w3[4] , w3[5] , w3[6] , w3[7] , w3[8] , w3[9] , w3[10] , w3[11] );
			w3[0] <= MSB_new( w3[0] , w2[1] , w4[2] , w4[3] , w4[4] , w4[5] , w4[6] , w4[7] , w4[8] , w4[9] , w4[10] , w4[11] );
			w4[0] <= MSB_new( w4[0] , w3[1] , w1[2] , w1[3] , w1[4] , w1[5] , w1[6] , w1[7] , w1[8] , w1[9] , w1[10] , w1[11] );
			cnt_w <= 2'b0;
		end
		default:begin end
	endcase
end
end

assign LMSresult1 = result1[31:12];
assign LMSresult2 = result2[31:12];
assign LMSresult3 = result3[31:12];
assign LMSresult4 = result4[31:12];

function [23:0] e_m;
    input  out;
    input signed [23:0] e;
    input signed [31:0] dif;
    input signed [23:0] term;
        if (out)
            e_m = dif - (term - e);
        else
            e_m = - dif  + (term + e);
endfunction

//function to perticularly update w of large(16) caps
//uw= 1/1024
function signed [27:0] MSB_1_new;
    input signed [27:0] MSB_1_old;
    input signed [27:0]  w2;
    input signed [27:0]  w3;
    input signed [27:0]  w4;
    input signed [27:0]  w5;
    input signed [27:0]  w6;
    input signed [27:0]  w7;
    input signed [27:0]  w8;
    input signed [27:0]  w9;
    input signed [27:0]  w10;
    input signed [27:0]  w11;
    MSB_1_new = MSB_1_old - (MSB_1_old>>uw)+( (w2 + w3 + w4 + w5 + w6 + w7 + w8 + w9 + w10 + w11 + 28'h001_0000)>>uw ); 
endfunction

//function to perticularly update w of large(32) caps
//uw= 1/1024
function signed [27:0] MSB_new;
    input signed [27:0] MSB_old;
    input signed [27:0]  w1;
    input signed [27:0]  w2;
    input signed [27:0]  w3;
    input signed [27:0]  w4;
    input signed [27:0]  w5;
    input signed [27:0]  w6;
    input signed [27:0]  w7;
    input signed [27:0]  w8;
    input signed [27:0]  w9;
    input signed [27:0]  w10;
    input signed [27:0]  w11;
    MSB_new = MSB_old - (MSB_old>>uw) +( (w1 + w2 + w3 + w4 + w5 + w6 + w7 + w8 + w9 + w10 + w11 + 28'h001_0000)>>uw ); 
endfunction

endmodule
