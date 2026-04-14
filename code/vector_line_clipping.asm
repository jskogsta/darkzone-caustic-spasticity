


// Calculate a vertex region code for a (x,y) coordinate pair
/*
  URL: https://code4run.com/line-clipping-algorithm-cohen-sutherland/
  URL: https://www.siggraph.org/education/materials/HyperGraph/scanline/clipping/clipsuco.htm
  1001 | 1000 | 1010
  ------------------
  0001 | 0000 | 0010
  ------------------
  0101 | 0100 | 0110
  --
  Inputs: 
  x_temp: Byte for x coordinate. 8 bit only.
  y_temp: Byte for y coordinate. 8 bit only.
  Outputs:
  xy_temp_region: Region code for x coordinate. Stored as a 8 bit value.
*/

//OutCode ComputeOutCode(double x, double y)
//  {
//          OutCode code;
//          code = INSIDE;          // initialised as being inside of [[clip window]]
//  
//          if (x < xmin)           // to the left of clip window
//                    code |= LEFT;
//          else if (x > xmax)      // to the right of clip window
//                    code |= RIGHT;
//          if (y < ymin)           // below the clip window
//                    code |= BOTTOM;
//          else if (y > ymax)      // above the clip window
//                    code |= TOP;
//  
//          return code;
//  }
//
//  1001 | 1000 | 1010
//  ------------------
//  0001 | 0000 | 0010
//  ------------------
//  0101 | 0100 | 0110
compute_vertex_region_code_xy_16bit: {
line_clip_area_calculate_region:
          lda #0
          sta xy_temp_region                      // reset the region code as we are creating a new one
          lda x_temp
          cmp xwmin
          lda x_temp+1
          sbc xwmin+1
          // can now use bmi or bpl for a postive or negative result
          // if x_temp < xwmin ... 40 - 50 .. result is negative
          bcc x_is_less_than_xwmin
          // next check is x is to the right of the window
          lda xwmax
          sbc x_temp
          lda xwmax+1
          sbc x_temp+1
          // 160 - 150 = 10 .. 120 - 150 = -30 
          bcc x_is_greater_than_xwmax
y_ywmin_check:
          // next check is y is above the window > only need to do 8 bit check as y is 200 pixels only
          sec
          lda y_temp
          sbc ywmin                     // 20 - 50 = -30
          bcc y_is_less_than_ywmin
          // next check is y is below the window > only need to do 8 bit check as y is 200 pixels only
          sec
          lda ywmax                     // 150 - 180 = -30
          sbc y_temp
          bcc y_is_more_than_ywmax
          // we are done.
          jmp compute_vertex_region_code_xy_done
y_is_less_than_ywmin:
          // y is above the window > set region code
          lda xy_temp_region 
          ora #%00001000
          sta xy_temp_region  
          jmp compute_vertex_region_code_xy_done
y_is_more_than_ywmax:
          // y is below the window > set region code
          lda xy_temp_region 
          ora #%00000100
          sta xy_temp_region  
          jmp compute_vertex_region_code_xy_done
x_is_greater_than_xwmax:
          // x is to the right of the window > set region code
          lda xy_temp_region
          ora #%00000010
          sta xy_temp_region 
          jmp y_ywmin_check
x_is_less_than_xwmin:
          // x is to the left of the window > set region code
          lda xy_temp_region
          ora #%00000001
          sta xy_temp_region
          jmp y_ywmin_check
compute_vertex_region_code_xy_done:
          // we have now computed the end point codes for all lines, and we need to check if accept or reject
          rts
}





CohenSutherlandLineClip: {
          // assume that the line will not be rejected
          lda #0
          sta clip_line_reject
          // Calculate the out codes for the two vertexes
          lda clip_line_x1
          sta x_temp
          lda clip_line_x1+1
          sta x_temp+1
          lda clip_line_y1
          sta y_temp
          jsr compute_vertex_region_code_xy_16bit
          // Region code is in xy_temp_region
          lda xy_temp_region
          sta vertex_region_code_1
          lda clip_line_x2
          sta x_temp
          lda clip_line_x2+1
          sta x_temp+1
          lda clip_line_y2
          sta y_temp
          jsr compute_vertex_region_code_xy_16bit
          lda xy_temp_region
          sta vertex_region_code_2
          // Both region codes have now been calculated     
line_clip_area_check_line_vertexes: 
          lda vertex_region_code_1
          ora vertex_region_code_2
          // bitwise OR is 0: both points inside windo - trivially accept and exit loop
          bne check_region_and
          rts
check_region_and:
          lda vertex_region_code_1
          and vertex_region_code_2
          // bitwise AND is not 0: both points share an outside zone (LEFT, RIGHT, TOP or BOTTOM), so both must be outside window: exit loop (accept is false)
          beq calculate_intersect  
          // set code to reject drawing line
          lda #1
          sta clip_line_reject
          rts
calculate_intersect:
          // At least one endpoint is outside the clip rectangle - pick it .. 
          // Read 's 4-bit code in order: Left-to-Right, Bottom-to-Top. 
          // When a set bit (1) is found, compute the intersection I of the corresponding window edge with the line from to . Replace with I and repeat the algorithm.
          // 1001 | 1000 | 1010
          // ------------------
          // 0001 | 0000 | 0010
          // ------------------
          // 0101 | 0100 | 0110
          // At least one endpoint is outside the  
          // rectangle, pick it. 
          // if (code1 != 0) 
          //        code_out = code1; 
          // else
          //        code_out = code2; 
          lda #%00000000
          cmp vertex_region_code_1
          beq vertex_region_code_1_zero
          // vertex_region_code_out = vertex_region_code_1
          lda vertex_region_code_1
          sta vertex_region_code_out
          jmp vertex_region_code_1_done
vertex_region_code_1_zero:
          // vertex_region_code_out = vertex_region_code_2
          lda vertex_region_code_2
          sta vertex_region_code_out
vertex_region_code_1_done:
          // 1001 | 1000 | 1010
          // ------------------
          // 0001 | 0000 | 0010
          // ------------------
          // 0101 | 0100 | 0110
          // check if the region code is to the left
          lda #%00000001
          eor vertex_region_code_out
          and #%00000001                // $ab = %10101011 (binary)
          beq left_next
          jmp check_vertex_1_to_right
left_next:
          // endpoint is to the left - calculate clip
          // y = y1 + (y2 - y1) * (xwmin - x1) / (x2 - x1);
          // x = xmin;
          lda #1
          sta calc_intersect_temp_debug
          // (y2 - y1)
          sec 
          lda clip_line_y2
          sbc clip_line_y1
          sta calc_intersect_temp_1_low
          lda clip_line_y2+1
          sbc clip_line_y1+1
          sta calc_intersect_temp_1_high
          // (xwmin - x1)
          sec
          lda xwmin
          sbc clip_line_x1
          sta calc_intersect_temp_2_low
          lda xwmin+1
          sbc clip_line_x1+1
          sta calc_intersect_temp_2_high
          // (y2 - y1) * (xwmin - x1)
          lda calc_intersect_temp_1_low
          sta mulplr
          lda calc_intersect_temp_1_high
          sta mulplr+1
          lda calc_intersect_temp_2_low
          sta mulcnd
          lda calc_intersect_temp_2_high
          sta mulcnd+1
          lda #$0                       // must set partial to zero
          sta partial
          sta partial+1
          jsr smul16bit                 // perform the multiplication
          lda mulplr                    // move product to result
          sta result
          lda mulplr+1
          sta result+1
          lda result
          sta calc_intersect_temp_3_low
          lda result+1
          sta calc_intersect_temp_3_high
          // (x2 - x1)
          sec
          lda clip_line_x2
          sbc clip_line_x1
          sta calc_intersect_temp_4_low
          lda clip_line_x2+1
          sbc clip_line_x1+1
          sta calc_intersect_temp_4_high
          // (y2 - y1) * (x_min - x1) / (x2 - x1)
          lda #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          lda calc_intersect_temp_3_low
          sta divend
          lda calc_intersect_temp_3_high
          sta divend+1
          lda calc_intersect_temp_4_low
          sta divsor
          lda calc_intersect_temp_4_high
          sta divsor+1
          jsr signed_divide_16_bit
          lda result2
          sta calc_intersect_temp_5_low
          lda result2+1
          sta calc_intersect_temp_5_high
          // y = y1 + (y2 - y1) * (xwmin - x1) / (x2 - x1);
          // Standard low byte addition - works for signed and unsigned. 
          clc
          lda clip_line_y1
          adc calc_intersect_temp_5_low
          sta y_temp
          // x = x_max
          lda xwmin
          sta calc_intersect_temp_7_low
          sta x_temp
          lda xwmin+1
          sta calc_intersect_temp_7_high
          sta x_temp+1
          jmp check_vertex_1_and_2
check_vertex_1_to_right:
          // 1001 | 1000 | 1010
          // ------------------
          // 0001 | 0000 | 0010
          // ------------------
          // 0101 | 0100 | 0110
          // check if the region code is to the left
          lda #%00000010
          eor vertex_region_code_out
          and #%00000010                // $ab = %10101011 (binary)
          beq right_next
          jmp check_vertex_1_to_bottom
right_next:
          lda #2
          sta calc_intersect_temp_debug
          // x = xmax;
          // y = y1 + (y2 - y1) * (xmax - x1) / (x2 - x1);
          // (y2 - y1)
          sec 
          lda clip_line_y2
          sbc clip_line_y1
          sta calc_intersect_temp_1_low
          lda clip_line_y2+1
          sbc clip_line_y1+1
          sta calc_intersect_temp_1_high
          // (xmax - x1)
          sec
          lda xwmax
          sbc clip_line_x1
          sta calc_intersect_temp_2_low
          lda xwmax+1
          sbc clip_line_x1+1
          sta calc_intersect_temp_2_high
          // (y2 - y1) * (xmax - x1)
          lda calc_intersect_temp_1_low
          sta mulplr
          lda calc_intersect_temp_1_high
          sta mulplr+1
          lda calc_intersect_temp_2_low
          sta mulcnd
          lda calc_intersect_temp_2_high
          sta mulcnd+1
          lda #$0                       // must set partial to zero
          sta partial
          sta partial+1
          jsr smul16bit                 // perform the multiplication
          lda mulplr                    // move product to result
          sta result
          lda mulplr+1
          sta result+1
          lda result
          sta calc_intersect_temp_3_low
          lda result+1
          sta calc_intersect_temp_3_high
          // (x2 - x1)
          sec
          lda clip_line_x2
          sbc clip_line_x1
          sta calc_intersect_temp_4_low
          lda clip_line_x2+1
          sbc clip_line_x1+1
          sta calc_intersect_temp_4_high
          // (y2 - y1) * (xmax - x1) / (x2 - x1)
          lda #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          lda calc_intersect_temp_3_low
          sta divend
          lda calc_intersect_temp_3_high
          sta divend+1
          lda calc_intersect_temp_4_low
          sta divsor
          lda calc_intersect_temp_4_high
          sta divsor+1
          jsr signed_divide_16_bit
          lda result2
          sta calc_intersect_temp_5_low
          lda result2+1
          sta calc_intersect_temp_5_high
          // y = y1 + (y2 - y1) * (xmax - x1) / (x2 - x1);
          // Standard low byte addition - works for signed and unsigned. 
          clc
          lda clip_line_y1
          adc calc_intersect_temp_5_low
          sta y_temp
          // x = x_max
          lda xwmax
          sta calc_intersect_temp_7_low
          sta x_temp
          lda xwmax+1
          sta calc_intersect_temp_7_high
          sta x_temp+1
          jmp check_vertex_1_and_2
check_vertex_1_to_bottom:
          // 1001 | 1000 | 1010
          // ------------------
          // 0001 | 0000 | 0010
          // ------------------
          // 0101 | 0100 | 0110
          lda #%00000100
          eor vertex_region_code_out
          and #%00000100
          beq bottom_next
          jmp check_vertex_1_to_top
bottom_next:
          // endpoint is to the bottom - calculate clip
          lda #3
          sta calc_intersect_temp_debug
          // x = x1 + (x2 - x1) * (ymax - y1) / (y2 - y1);
          // y = ymax;
          // (x2 - x1)
          sec 
          lda clip_line_x2
          sbc clip_line_x1
          sta calc_intersect_temp_1_low
          lda clip_line_x2+1
          sbc clip_line_x1+1
          sta calc_intersect_temp_1_high
          // (ymax - y1)
          sec
          lda ywmax
          sbc clip_line_y1
          sta calc_intersect_temp_2_low
          lda ywmax+1
          sbc clip_line_y1+1
          sta calc_intersect_temp_2_high
          // (x2 - x1) * (ymax - y1)
          lda calc_intersect_temp_1_low
          sta mulplr
          lda calc_intersect_temp_1_high
          sta mulplr+1
          lda calc_intersect_temp_2_low
          sta mulcnd
          lda calc_intersect_temp_2_high
          sta mulcnd+1
          lda #$0                       // must set partial to zero
          sta partial
          sta partial+1
          jsr smul16bit                 // perform the multiplication
          lda mulplr                    // move product to result
          sta result
          lda mulplr+1
          sta result+1
          lda result
          sta calc_intersect_temp_3_low
          lda result+1
          sta calc_intersect_temp_3_high
          // (y2 - y1)
          sec
          lda clip_line_y2
          sbc clip_line_y1
          sta calc_intersect_temp_4_low
          lda clip_line_y2+1
          sbc clip_line_y1+1
          sta calc_intersect_temp_4_high
          // (x2 - x1) * (ymax - y1) / (y2 - y1)
          lda #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          lda calc_intersect_temp_3_low
          sta divend
          lda calc_intersect_temp_3_high
          sta divend+1
          lda calc_intersect_temp_4_low
          sta divsor
          lda calc_intersect_temp_4_high
          sta divsor+1
          jsr signed_divide_16_bit
          lda result2
          sta calc_intersect_temp_5_low
          lda result2+1
          sta calc_intersect_temp_5_high
          // x = x1 + (x2 - x1) * (ymax - y1) / (y2 - y1);
          // Standard low byte addition - works for signed and unsigned. 
          clc
          lda clip_line_x1
          adc calc_intersect_temp_5_low
          sta x_temp
          sta calc_intersect_temp_6_low
          lda clip_line_x1+1
          adc calc_intersect_temp_5_high
          sta x_temp+1
          sta calc_intersect_temp_6_high
          // y = ymax;
          lda ywmax
          sta calc_intersect_temp_7_low
          sta y_temp
          jmp check_vertex_1_and_2
check_vertex_1_to_top:
          // 1001 | 1000 | 1010
          // ------------------
          // 0001 | 0000 | 0010
          // ------------------
          // 0101 | 0100 | 0110
          lda #%00001000
          eor vertex_region_code_out
          and #%00001000
          beq top_next
          jmp check_vertex_1_and_2
top_next:
          lda #4
          sta calc_intersect_temp_debug
          // x = x1 + (x2 - x1) * (ymin - y1) / (y2 - y1);
          // y = ymin;
          // (x2 - x1)
          sec 
          lda clip_line_x2
          sbc clip_line_x1
          sta calc_intersect_temp_1_low
          lda clip_line_x2+1
          sbc clip_line_x1+1
          sta calc_intersect_temp_1_high
          // (ymin - y1)
          sec
          lda ywmin
          sbc clip_line_y1
          sta calc_intersect_temp_2_low
          lda ywmin+1
          sbc clip_line_y1+1
          sta calc_intersect_temp_2_high
          // (x2 - x1) * (ymin - y1)
          lda calc_intersect_temp_1_low
          sta mulplr
          lda calc_intersect_temp_1_high
          sta mulplr+1
          lda calc_intersect_temp_2_low
          sta mulcnd
          lda calc_intersect_temp_2_high
          sta mulcnd+1
          lda #$0                       // must set partial to zero
          sta partial
          sta partial+1
          jsr smul16bit                 // perform the multiplication
          lda mulplr                    // move product to result
          sta result
          lda mulplr+1
          sta result+1
          lda result
          sta calc_intersect_temp_3_low
          lda result+1
          sta calc_intersect_temp_3_high
          // (y2 - y1)
          sec
          lda clip_line_y2
          sbc clip_line_y1
          sta calc_intersect_temp_4_low
          lda clip_line_y2+1
          sbc clip_line_y1+1
          sta calc_intersect_temp_4_high
          // (x2 - x1) * (ymin - y1) / (y2 - y1)
          lda #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          lda calc_intersect_temp_3_low
          sta divend
          lda calc_intersect_temp_3_high
          sta divend+1
          lda calc_intersect_temp_4_low
          sta divsor
          lda calc_intersect_temp_4_high
          sta divsor+1
          jsr signed_divide_16_bit
          lda result2
          sta calc_intersect_temp_5_low
          lda result2+1
          sta calc_intersect_temp_5_high
          // x = x1 + (x2 - x1) * (ymin - y1) / (y2 - y1)
          // Standard low byte addition - works for signed and unsigned. 
          clc
          lda clip_line_x1
          adc calc_intersect_temp_5_low
          sta x_temp
          sta calc_intersect_temp_6_low
          lda clip_line_x1+1
          adc calc_intersect_temp_5_high
          sta x_temp+1
          sta calc_intersect_temp_6_high
          // y = ymin;
          lda ywmin
          sta calc_intersect_temp_7_low
          sta y_temp
check_vertex_1_and_2:
          // need to check which endpoint we picked up & replace with new (x,y)
          lda vertex_region_code_out
          cmp vertex_region_code_1
          bne vertex_region_code_2_is_the_right_one
          // we picked up vertex_region_code_1, so replace its (x,y)  
          lda x_temp
          sta clip_line_x1
          lda x_temp+1
          sta clip_line_x1+1
          lda y_temp
          sta clip_line_y1
          // compute new vertex_region_code_1
          lda clip_line_x1
          sta x_temp
          lda clip_line_x1+1
          sta x_temp+1
          lda clip_line_y1
          sta y_temp
          //jsr compute_vertex_region_code_xy_8bit
          jsr compute_vertex_region_code_xy_16bit
          lda xy_temp_region
          sta vertex_region_code_1
          jmp check_vertex_stored
vertex_region_code_2_is_the_right_one:
          // we picked up vertex_region_code_2, so replace its (x,y)
          lda x_temp
          sta clip_line_x2
          lda x_temp+1
          sta clip_line_x2+1
          lda y_temp
          sta clip_line_y2
          // compute new vertex_region_code_2
          lda clip_line_x2
          sta x_temp
          lda clip_line_x2+1
          sta x_temp+1
          lda clip_line_y2
          sta y_temp
          jsr compute_vertex_region_code_xy_16bit 
          lda xy_temp_region
          sta vertex_region_code_2
check_vertex_stored:
          jmp line_clip_area_check_line_vertexes
}
