// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
//  SUB ROUTINES
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=


logo_float_routine: {
          lda $d012    
          cmp #$ff                      // wait on raster line $ff?
          bne logo_float_routine        // still not there, so lets wait!
          lda $d011
          and #%11111000
          ora y_coords, Y
          sta $d011 
          lda $d016
          and #%11111000
          ora x_coords, Y
          sta $d016
          iny
          rts 
}
//==================================================================================== 





//==================================================================================== 
// Color wash for the scroller
// 
// COLOR MEMORY
//
// Color memory can NOT move. It is always located at locations 55296
// ($D800) through 56295 ($DBE7).
// URL: http://www.zimmers.net/cbmpics/cbm/c64/c64prg.txt
// URL: http://tnd64.unikat.sk (The Colour Washing routine)
//==================================================================================== 
colwash:              
     lda colour+$00 
     sta colour+$28 
     ldx #$00 
cycle:                
     lda colour+$01,x 
     sta colour+$00,x 
     lda colour,x 
     sta $d800+22*40,x 
     sta $d800+23*40,x 
     sta $d800+24*40,x 
     inx 
     cpx #$28 
     bne cycle 
     rts

part_1_scroller_update_char_row: {
     lda framecount
     and #7
     bne noscroll
     ldx #$00
moveline:
     lda (text_mode_screen_memory_2)+23*40+1, x     // move one cell/char to the left
     sta (text_mode_screen_memory_2)+23*40, x
     inx
     cpx #39                       // have we done the whole line? 
     bne moveline                  // if not, then iterate through 

     // pulls the next character from scroltext memory reference based on charpos 
     clc
     lda charpos 
     adc #<scrolltext
     sta charpos_temp_lo

     lda charpos+1
     adc #>scrolltext
     sta charpos_temp_hi

     ldy #0
     lda (charpos_temp_lo),y
     sta (text_mode_screen_memory_2)+23*40+39

     // this moves the charpos pointer one out to the right so points to the right position
     add16_imm8(charpos, 1)

     // wrap around for scroll char pos
     lda charpos+0
     cmp #<(scrolltextend-scrolltext)
     bne noscroll
     lda charpos+1
     cmp #>(scrolltextend-scrolltext)
     bne noscroll
     lda #0
     sta charpos
     sta charpos+1
noscroll:
     rts
}
//==================================================================================== 


////============================ 
//// Clear bit map $a000-bf40
////
//// improved syntax for better readability
//// unrolled loop to fill 8000 bytes of screen bitmap // 32 * 250 = 8000
////========================== 
//bitmap_screen_clear:
//     lda #$00
//     tax
//clear1:   sta $a000,x
//     sta $a100,x
//     sta $a200,x
//     sta $a300,x
//     sta $a400,x
//     sta $a500,x
//     sta $a600,x
//     sta $a700,x
//     sta $a800,x
//     sta $a900,x
//     sta $aa00,x
//     sta $ab00,x
//     sta $ac00,x
//     sta $ad00,x
//     sta $ae00,x
//     sta $af00,x
//     sta $b000,x
//     sta $b100,x
//     sta $b200,x
//     sta $b300,x
//     sta $b400,x
//     sta $b500,x
//     sta $b600,x
//     sta $b700,x
//     sta $b800,x
//     sta $b900,x
//     sta $ba00,x
//     sta $bb00,x
//     sta $bc00,x
//     sta $bd00,x
//     sta $be00,x
//     sta $bf00,x
//     dex
//     bne clear1
//     rts


//==================================================================================== 
// Pref mem
//==================================================================================== 
pref_mem: {
raster2:
     lda $d011                // read screen control register #1. 
     bpl raster2 
     SwitchVICBank(vic_bank_2)
     SetScreenMemory(screen_memory_2 - vic_base_2)
     SetBitmapAddress(bitmap_address_2 - vic_base_2)
     rts
}
//==================================================================================== 



//==================================================================================== 
// Alt mem: bitmap memory from 24576, screen memory from 23552 
//==================================================================================== 
alt_mem: {
raster1:
     lda $d011                     // read screen control register #1
     bpl raster1
     SwitchVICBank(vic_bank_3)
     SetScreenMemory(screen_memory_3 - vic_base_3)
     SetBitmapAddress(bitmap_address_3 - vic_base_3)
     rts 
}
//==================================================================================== 



//==================================================================================== 
// Clear primary bitmap screen buffer
//==================================================================================== 
ClearBitmapBuffer1: {
    ldx #$00
    lda #$00
!loop:
    sta bitmap_address_2,x
    sta (bitmap_address_2 + $100),x
    sta (bitmap_address_2 + $200),x
    sta (bitmap_address_2 + $300),x
    sta (bitmap_address_2 + $400),x
    sta (bitmap_address_2 + $500),x
    sta (bitmap_address_2 + $600),x
    sta (bitmap_address_2 + $700),x
    sta (bitmap_address_2 + $800),x
    sta (bitmap_address_2 + $900),x
    sta (bitmap_address_2 + $a00),x
    sta (bitmap_address_2 + $b00),x
    sta (bitmap_address_2 + $c00),x
    sta (bitmap_address_2 + $d00),x
    sta (bitmap_address_2 + $e00),x
    sta (bitmap_address_2 + $f00),x
    sta (bitmap_address_2 + $1000),x
    sta (bitmap_address_2 + $1100),x
    sta (bitmap_address_2 + $1200),x
    sta (bitmap_address_2 + $1300),x
    sta (bitmap_address_2 + $1400),x
    sta (bitmap_address_2 + $1500),x
    sta (bitmap_address_2 + $1600),x
    sta (bitmap_address_2 + $1700),x
    sta (bitmap_address_2 + $1800),x
    sta (bitmap_address_2 + $1900),x
    sta (bitmap_address_2 + $1a00),x
    sta (bitmap_address_2 + $1b00),x
    sta (bitmap_address_2 + $1c00),x
    sta (bitmap_address_2 + $1d00),x
    sta (bitmap_address_2 + $1e00),x
    sta (bitmap_address_2 + $1f00),x
    dex
    bne !loop-
    rts
}
//==================================================================================== 


//==================================================================================== 
// Clear primary bitmap screen buffer - partial only - bottom of screen with vector text
//==================================================================================== 
ClearBitmapBuffer1_partial_bottom: {
    ldx #$00
    lda #$00
!loop:
//    sta bitmap_address_2,x
//    sta (bitmap_address_2 + $100),x
//    sta (bitmap_address_2 + $200),x
//    sta (bitmap_address_2 + $300),x
//    sta (bitmap_address_2 + $400),x
//    sta (bitmap_address_2 + $500),x
//    sta (bitmap_address_2 + $600),x
//    sta (bitmap_address_2 + $700),x
//    sta (bitmap_address_2 + $800),x
//    sta (bitmap_address_2 + $900),x
//    sta (bitmap_address_2 + $a00),x
//    sta (bitmap_address_2 + $b00),x
//    sta (bitmap_address_2 + $c00),x
//    sta (bitmap_address_2 + $d00),x
//    sta (bitmap_address_2 + $e00),x
//    sta (bitmap_address_2 + $f00),x
//    sta (bitmap_address_2 + $1000),x
//    sta (bitmap_address_2 + $1100),x
//    sta (bitmap_address_2 + $1200),x
//    sta (bitmap_address_2 + $1300),x
//    sta (bitmap_address_2 + $1400),x
//    sta (bitmap_address_2 + $1500),x
    sta (bitmap_address_2 + $1600),x
    sta (bitmap_address_2 + $1700),x
    sta (bitmap_address_2 + $1800),x
    sta (bitmap_address_2 + $1900),x
    sta (bitmap_address_2 + $1a00),x
    sta (bitmap_address_2 + $1b00),x
    sta (bitmap_address_2 + $1c00),x
    sta (bitmap_address_2 + $1d00),x
//    sta (bitmap_address_2 + $1e00),x
//    sta (bitmap_address_2 + $1f00),x
    dex
    bne !loop-

    ldx #$39
    lda #$f0
    // clear out screen memory - have to set the pen color so the vectors are seen
color_memory:
//    sta screen_memory_2,x
//    sta (screen_memory_2 + 39 ),x
//    sta (screen_memory_2 + 78 ),x
//    sta (screen_memory_2 + 117 ),x
//    sta (screen_memory_2 + 156 ),x
//    sta (screen_memory_2 + 195 ),x
//    sta (screen_memory_2 + 234 ),x
//    sta (screen_memory_2 + 273 ),x
//    sta (screen_memory_2 + 312 ),x
//    sta (screen_memory_2 + 351 ),x
//    sta (screen_memory_2 + 390 ),x
//    sta (screen_memory_2 + 429 ),x
//    sta (screen_memory_2 + 468 ),x
//    sta (screen_memory_2 + 507 ),x
//    sta (screen_memory_2 + 546 ),x
//    sta (screen_memory_2 + 585 ),x
//    sta (screen_memory_2 + 624 ),x
    sta (screen_memory_2 + 663 ),x
    sta (screen_memory_2 + 702 ),x
    sta (screen_memory_2 + 741 ),x
    sta (screen_memory_2 + 780 ),x
    sta (screen_memory_2 + 819 ),x
    sta (screen_memory_2 + 858 ),x
    sta (screen_memory_2 + 897 ),x
    sta (screen_memory_2 + 936 ),x
    dex 
    bne color_memory

    rts
}
//==================================================================================== 


//==================================================================================== 
// Clear secondary bitmap screen buffer
//==================================================================================== 
ClearBitmapBuffer2: {
    ldx #$00
    lda #$00
!loop:
    sta bitmap_address_3,x
    sta (bitmap_address_3 + $100),x
    sta (bitmap_address_3 + $200),x
    sta (bitmap_address_3 + $300),x
    sta (bitmap_address_3 + $400),x
    sta (bitmap_address_3 + $500),x
    sta (bitmap_address_3 + $600),x
    sta (bitmap_address_3 + $700),x
    sta (bitmap_address_3 + $800),x
    sta (bitmap_address_3 + $900),x
    sta (bitmap_address_3 + $a00),x
    sta (bitmap_address_3 + $b00),x
    sta (bitmap_address_3 + $c00),x
    sta (bitmap_address_3 + $d00),x
    sta (bitmap_address_3 + $e00),x
    sta (bitmap_address_3 + $f00),x
    sta (bitmap_address_3 + $1000),x
    sta (bitmap_address_3 + $1100),x
    sta (bitmap_address_3 + $1200),x
    sta (bitmap_address_3 + $1300),x
    sta (bitmap_address_3 + $1400),x
    sta (bitmap_address_3 + $1500),x
    sta (bitmap_address_3 + $1600),x
    sta (bitmap_address_3 + $1700),x
    sta (bitmap_address_3 + $1800),x
    sta (bitmap_address_3 + $1900),x
    sta (bitmap_address_3 + $1a00),x
    sta (bitmap_address_3 + $1b00),x
    sta (bitmap_address_3 + $1c00),x
    sta (bitmap_address_3 + $1d00),x
    sta (bitmap_address_3 + $1e00),x
    sta (bitmap_address_3 + $1ef9),x
    dex
    bne !loop-
    rts
}
//==================================================================================== 


//==================================================================================== 
// Clear secondary bitmap screen buffer - partial only - bottom of screen with vector text
//==================================================================================== 
ClearBitmapBuffer2_partial_bottom: {
    ldx #$00
    lda #$00
    // clear out bitmap
!loop:
//    sta bitmap_address_3,x
//    sta (bitmap_address_3 + $100),x
//    sta (bitmap_address_3 + $200),x
//    sta (bitmap_address_3 + $300),x
//    sta (bitmap_address_3 + $400),x
//    sta (bitmap_address_3 + $500),x
//    sta (bitmap_address_3 + $600),x
//    sta (bitmap_address_3 + $700),x
//    sta (bitmap_address_3 + $800),x
//    sta (bitmap_address_3 + $900),x
//    sta (bitmap_address_3 + $a00),x
//    sta (bitmap_address_3 + $b00),x
//    sta (bitmap_address_3 + $c00),x
//    sta (bitmap_address_3 + $d00),x
//    sta (bitmap_address_3 + $e00),x
//    sta (bitmap_address_3 + $f00),x
//    sta (bitmap_address_3 + $1000),x
//    sta (bitmap_address_3 + $1100),x
//    sta (bitmap_address_3 + $1200),x
//    sta (bitmap_address_3 + $1300),x
//    sta (bitmap_address_3 + $1400),x
//    sta (bitmap_address_3 + $1500),x
    sta (bitmap_address_3 + $1600),x
    sta (bitmap_address_3 + $1700),x
    sta (bitmap_address_3 + $1800),x
    sta (bitmap_address_3 + $1900),x
    sta (bitmap_address_3 + $1a00),x
    sta (bitmap_address_3 + $1b00),x
    sta (bitmap_address_3 + $1c00),x
    sta (bitmap_address_3 + $1d00),x
//    sta (bitmap_address_3 + $1e00),x
//    sta (bitmap_address_3 + $1ef9),x
    dex
    bne !loop-

    ldx #$39
    lda #$f0
    // clear out screen memory - have to set the pen color so the vectors are seen
color_memory:
//    sta screen_memory_3,x
//    sta (screen_memory_3 + 39 ),x
//    sta (screen_memory_3 + 78 ),x
//    sta (screen_memory_3 + 117 ),x
//    sta (screen_memory_3 + 156 ),x
//    sta (screen_memory_3 + 195 ),x
//    sta (screen_memory_3 + 234 ),x
//    sta (screen_memory_3 + 273 ),x
//    sta (screen_memory_3 + 312 ),x
//    sta (screen_memory_3 + 351 ),x
//    sta (screen_memory_3 + 390 ),x
//    sta (screen_memory_3 + 429 ),x
//    sta (screen_memory_3 + 468 ),x
//    sta (screen_memory_3 + 507 ),x
//    sta (screen_memory_3 + 546 ),x
//    sta (screen_memory_3 + 585 ),x
//    sta (screen_memory_3 + 624 ),x
    sta (screen_memory_3 + 663 ),x
    sta (screen_memory_3 + 702 ),x
    sta (screen_memory_3 + 741 ),x
    sta (screen_memory_3 + 780 ),x
    sta (screen_memory_3 + 819 ),x
    sta (screen_memory_3 + 858 ),x
    sta (screen_memory_3 + 897 ),x
    sta (screen_memory_3 + 936 ),x
    dex 
    bne color_memory
    rts
}
//==================================================================================== 


//==================================================================================== 
// Time Delay 1
//
// This subroutine can be used to generate time delays between 26 microseconds and
// 329 milliseconds, with a resolution of 5 microseconds. The contents of locations 
// $20 and $21 select the duration of the time delay.
//
// A value of one in $20 and $21 generates the minimum time delay, 26 microseconds.
// Each additional increment in location $20 generates a 5 microsecond time delay.
// Each additonal increment in location $21 generates a 1284 microsecond time delay.
//
// Page 85 in 6502 Application Design (URL: https://mirror.thelifeofkenneth.com/sites/remotecpu.com/Commodore/Reference%20Material/Books/General%20Programming%20Books/6502%20Software%20Design.pdf )
//
//==================================================================================== 
time_delay_1: {
    // lets preserve the registers
    pha 
    txa
    pha 
    tya 
    pha 

    ldx $20         // load x with 5 micro second count
    ldy #10         // load y with 1284 micro count
wait:
    dex
    bne wait        // loop until x is zero
    dey
    bne wait        // loop until both x & y are zero

    // lets restore the registers
    pla
    tay 
    pla 
    tax 
    pla 

    rts
}

time_delay_2: {
    // lets preserve the registers
    pha 
    txa
    pha 
    tya 
    pha 

    ldx $20         // load x with 5 micro second count
    ldy #10         // load y with 1284 micro count
wait:
    dex
    bne wait        // loop until x is zero
    dey
    bne wait        // loop until both x & y are zero

    // lets restore the registers
    pla
    tay 
    pla 
    tax 
    pla 

    rts
}
//==================================================================================== 

time_delay_5_second: {
hafmin:
    lda #16        // load A with decimal 100
gendly:
    ldx #$a5        // X = 165 ..... load x and y for a 300-msec time delay
    ldy #$ea        // Y = 234
wait:
    dex
    bne wait
    dey 
    bne wait 
    sec 
    sbc #01         // decrement the timing byte
    bne gendly
    rts
}

time_delay_30_second: {
hafmin:
    lda #100        // load A with decimal 100
gendly:
    ldx #$a5        // load x anf y for a 300-msec time delay
    ldy #$ea 
wait:
    dex
    bne wait
    dey 
    bne wait 
    sec 
    sbc #01         // decrement the timing byte
    bne gendly
    rts
}


//==================================================================================== 
// Draw horisontal 'opening' line
//
// This subroutine will draw a gradually 'opening' horisontal line in the hires mode.
// 
// Args: 
//    width: the number of pixels wide the horisontal line will be
//    row: which y row on the screen the line will be drawn on
//    column: which x coordinate the line will start opening form.
//
//==================================================================================== 
draw_horisontal_opening_line: {

  // draw test box for clipping
  // first line - top across
  lda #0
  sta x1
  lda #0
  sta x1+1
  lda #70
  sta y1

  lda #64
  sta x2
  lda #1
  sta x2+1
  lda #70
  sta y2
  jsr linedraw_a000

  rts

}
//==================================================================================== 



//==================================================================================== 
// Setting & erasing a point on a hires 320x200 screen
//
// This routine sets or erases a point on the hires screen based
// on coordinates and drawmode determined before-hand.  you can change
// "screen" to wherever your hires screen is located.
// plotPoint works by first determining which 8x8 cell the point is
// located in and uses tables to figure that out.
// The in-cell offset is determined by just isolating the lowest 3 bits
// of each point (0-7).  The pixel masking uses tables, too.
// 
// This routine uses several lookup tables included below. Please refer to the screen
// buffer defined, which may require changes if your buffer is different to what
// I used when doing this routine. 
//
// Args: 
//   pointX:   .byte 0,0   // 0-319
//   pointY:   .byte 0     // 0-199
//   drawmode: .byte 0     // 0 = erase point, 1 =set point
//
// Example code for setting a point:
// 
//   lda #1          // set point
//   sta drawmode
//   lda #100
//   sta pointY
//   lda #100
//   sta pointX
//   lda #0
//   sta pointX+1
//   jsr plotPoint
// 
// Example code for erasing a point:
//
//   lda #0          // erase point
//   sta drawmode
//   lda #100
//   sta pointY
//   lda #100
//   sta pointX
//   lda #0
//   sta pointX+1
//   jsr plotPoint
//
// Adapted to Kick Assembler from the following URL: 
// URL: https://www.lemon64.com/forum/viewtopic.php?t=50010&start=0
//
//==================================================================================== 
plotPoint: {

  //-------------------------
  //calc Y-cell, divide by 8
  //y/8 is y-cell table index
  //-------------------------
  lda pointY
  lsr                         // / 2
  lsr                         // / 4
  lsr                         // / 8
  tay                         // tbl_8,y index
  
  //------------------------
  //calc X-cell, divide by 8
  //divide 2-byte pointX / 8
  //------------------------
  ror pointX+1                // rotate the high byte into carry flag
  lda pointX
  ror                         // lo byte / 2 (rotate C into low byte)
  lsr                         // lo byte / 4
  lsr                         // lo byte / 8
  tax                         // tbl_8,x index
  
  //----------------------------------
  //add x & y to calc cell point is in
  //----------------------------------
  clc
  
  lda tbl_vbaseLo,y           // table of screen row base addresses
  adc tbl_8Lo,x               // + (8 * Xcell)
  sta dest_lo                    // = cell address
  
  lda tbl_vbaseHi,y           // do the high byte
  adc tbl_8Hi,x
  sta dest_hi
  
  //---------------------------------
  //get in-cell offset to point (0-7)
  //---------------------------------
  lda pointX                  // get pointX offset from cell topleft
  and #%00000111              // 3 lowest bits = (0-7)
  tax                         // put into index register
  
  lda pointY                  // get pointY offset from cell topleft
  and #%00000111              // 3 lowest bits = (0-7)
  tay                         // put into index register
  
  //----------------------------------------------
  //depending on drawmode, routine draws or erases
  //----------------------------------------------
  
  lda drawmode                // (0 = erase, 1 = set)
  beq erase                   // if = 0 then branch to clear the point
  
  //---------
  //set point
  //---------
  lda (dest_lo),y             // get row with point in it
  ora tbl_orbit,x             // isolate and set the point
  sta (dest_lo),y             // write back to screen
  jmp past                    // skip the erase-point section
  
  //-----------
  //erase point
  //-----------
  erase:                      // handled same way as setting a point
  lda (dest_lo),y             // just with opposite bit-mask
  and tbl_andbit,x            // isolate and erase the point
  sta (dest_lo),y             // write back to screen
  
  past:
  rts
}

// -------------------------------------------------------------------------------
// plotPoint data (this should be moved into where the sub routine exist)
// -------------------------------------------------------------------------------

pointX:   .byte 0,0   // 0-319
pointY:   .byte 0     // 0-199
drawmode: .byte 0     // 0 = erase point, 1 =set point

//Copy_Bitmap_Y_Table_Hi: .fill 200, >bitmap_address_3+[320*floor(i/8)]+[i&7]
//Copy_Bitmap_Y_Table_Lo: .fill 200, <bitmap_address_3+[320*floor(i/8)]+[i&7]

//tbl_vbaseLo: .fill 25, <bitmap_address_3+[i*320]

tbl_vbaseLo:
.byte <bitmap_address_3+[ 0*320],<bitmap_address_3+[ 1*320],<bitmap_address_3+[ 2*320],<bitmap_address_3+[ 3*320]
.byte <bitmap_address_3+[ 4*320],<bitmap_address_3+[ 5*320],<bitmap_address_3+[ 6*320],<bitmap_address_3+[ 7*320]
.byte <bitmap_address_3+[ 8*320],<bitmap_address_3+[ 9*320],<bitmap_address_3+[10*320],<bitmap_address_3+[11*320]
.byte <bitmap_address_3+[12*320],<bitmap_address_3+[13*320],<bitmap_address_3+[14*320],<bitmap_address_3+[15*320]
.byte <bitmap_address_3+[16*320],<bitmap_address_3+[17*320],<bitmap_address_3+[18*320],<bitmap_address_3+[19*320]
.byte <bitmap_address_3+[20*320],<bitmap_address_3+[21*320],<bitmap_address_3+[22*320],<bitmap_address_3+[23*320]
.byte <bitmap_address_3+[24*320]

//tbl_vbaseHi: .fill 25, >bitmap_address_3+[i*320]

tbl_vbaseHi:
.byte >bitmap_address_3+[ 0*320],>bitmap_address_3+[ 1*320],>bitmap_address_3+[ 2*320],>bitmap_address_3+[ 3*320]
.byte >bitmap_address_3+[ 4*320],>bitmap_address_3+[ 5*320],>bitmap_address_3+[ 6*320],>bitmap_address_3+[ 7*320]
.byte >bitmap_address_3+[ 8*320],>bitmap_address_3+[ 9*320],>bitmap_address_3+[10*320],>bitmap_address_3+[11*320]
.byte >bitmap_address_3+[12*320],>bitmap_address_3+[13*320],>bitmap_address_3+[14*320],>bitmap_address_3+[15*320]
.byte >bitmap_address_3+[16*320],>bitmap_address_3+[17*320],>bitmap_address_3+[18*320],>bitmap_address_3+[19*320]
.byte >bitmap_address_3+[20*320],>bitmap_address_3+[21*320],>bitmap_address_3+[22*320],>bitmap_address_3+[23*320]
.byte >bitmap_address_3+[24*320]

tbl_8Lo:
.byte <[ 0*8],<[ 1*8],<[ 2*8],<[ 3*8],<[ 4*8],<[ 5*8],<[ 6*8],<[ 7*8],<[ 8*8],<[ 9*8]
.byte <[10*8],<[11*8],<[12*8],<[13*8],<[14*8],<[15*8],<[16*8],<[17*8],<[18*8],<[19*8]
.byte <[20*8],<[21*8],<[22*8],<[23*8],<[24*8],<[25*8],<[26*8],<[27*8],<[28*8],<[29*8]
.byte <[30*8],<[31*8],<[32*8],<[33*8],<[34*8],<[35*8],<[36*8],<[37*8],<[38*8],<[39*8]

tbl_8Hi:
.byte >[ 0*8],>[ 1*8],>[ 2*8],>[ 3*8],>[ 4*8],>[ 5*8],>[ 6*8],>[ 7*8],>[ 8*8],>[ 9*8]
.byte >[10*8],>[11*8],>[12*8],>[13*8],>[14*8],>[15*8],>[16*8],>[17*8],>[18*8],>[19*8]
.byte >[20*8],>[21*8],>[22*8],>[23*8],>[24*8],>[25*8],>[26*8],>[27*8],>[28*8],>[29*8]
.byte >[30*8],>[31*8],>[32*8],>[33*8],>[34*8],>[35*8],>[36*8],>[37*8],>[38*8],>[39*8]

tbl_orbit:
.byte %10000000
.byte %01000000
.byte %00100000
.byte %00010000
.byte %00001000
.byte %00000100
.byte %00000010
.byte %00000001

tbl_andbit:
.byte %01111111
.byte %10111111
.byte %11011111
.byte %11101111
.byte %11110111
.byte %11111011
.byte %11111101
.byte %11111110 

//==================================================================================== 









//
// Fill screen memory with a value.
//
// Args:
//      address: Absolute base address of screen memory.
//      value: byte value to fill screen memory with
//
//.macro FillScreenMemory(address, value) {
//    //
//    // Screen memory is 40 * 25 = 1000 bytes ($3E8 bytes)
//    //
//    ldx #$00
//    lda #value
//    // fill the first 255*3=765 bytes
//!loop:
//    sta address,x
//    sta (address + $100),x
//    sta (address + $200),x
//    dex
//    bne !loop-
//
//    // fill the last 232 bytes; e.g. 
//    ldx #$e8
//!loop:
//    sta (address + $2ff),x     // Start one byte below the area we're clearing
//                               // That way we can bail directly when zero without an additional comparison
//    dex
//    bne !loop-
//}





