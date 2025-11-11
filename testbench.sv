`timescale 1ns/1ps

module testbench;

  localparam int W = 225;
  localparam int H = 225;
  localparam int N = W * H;
  localparam int NUM_BUFFERS = 3;
  
  byte unsigned img [0:N-1];
  byte unsigned img_out [0:N-1];
  byte unsigned line_buf [0:NUM_BUFFERS-1][0:W-1];
  byte unsigned img_out_row[0:W-1];
  
  mean_filter #(.W(W)) m(
    .row0(line_buf[0]),
    .row1(line_buf[1]),
    .row2(line_buf[2]),
    .row_out(img_out_row)
  );
    
  initial begin
    $readmemh("C:/Users/josep/Desktop/lena.hex", img, 0, N-1);
    
    // Loads the first 3 rows into the line buffers
    for (int j = 0; j < W; j++) begin
      line_buf[0][j] = img[0*W + j];
      line_buf[1][j] = img[1*W + j];
      line_buf[2][j] = img[2*W + j];
    end
    
    // Mean filter
    for (int row = 1; row < H-1; row++) begin
        for (int col = 1; col < W-1; col++) begin
            img_out[row*W + col] = img_out_row[col];
        end
        
        // Get next row and repeat the process
        // Move the rows up one
        if (row < H - 2) begin
            for (int j = 0; j < W; j++) begin
                line_buf[0][j] = line_buf[1][j];
                line_buf[1][j] = line_buf[2][j];
                line_buf[2][j] = img[(row + 2) * W + j];
            end
        end 
        #0;
    end
    $writememh("C:/Users/josep/Desktop/out.hex", img_out);
    $finish;
  end
endmodule
