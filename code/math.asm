// ========================================================================
// Description: 16 bit addtion
//                                                                        
// Input: Two 16-bit unsigned values in
//        num1lo:   
//        num1hi:   
//        num2lo:   
//        num2hi:   
// Output: 16-bit unsigned value in PRODUCT                               
//        resultlo:
//        resulthi:
add_16_bit: {
     clc                 // clear carry
     lda num1lo
     adc num2lo
     sta resultlo        // store sum of LSBs
     lda num1hi
     adc num2hi          // add the MSBs using carry from
     sta resulthi        // the previous calculation
     rts
}


// ========================================================================
// Description: 16 bit subtraction
//                                                                        
// Input: Two 16-bit unsigned values in
//        num1lo:   
//        num1hi:   
//        num2lo:   
//        num2hi:   
// Output: 16-bit unsigned value in PRODUCT                               
//        resultlo:
//        resulthi:
subtract_16_bit: {
     sec                 // set carry for borrow purpose
     lda num1lo
     sbc num2lo          // perform subtraction on the LSBs
     sta resultlo        // store sum of LSBs
     lda num1hi          // do the same for the MSBs, with carry
     sbc num2hi          // set according to the previous result
     sta resulthi        // the previous calculation
     rts
}

// ========================================================================
// Description: Unsigned 8-bit multiplication with unsigned 16-bit result.
//                                                                        
// Input: 8-bit unsigned value in T1                                      
//        8-bit unsigned value in T2                                      
//        Carry=0: Re-use T1 from previous multiplication (faster)        
//        Carry=1: Set T1 (slower)                                        
//                                                                        
// Output: 16-bit unsigned value in PRODUCT                               
//                                                                        
// Clobbered: PRODUCT, X, A, C                                            
//                                                                        
// Allocation setup: T1,T2 and PRODUCT preferably on Zero-page.           
//                   square1_lo, square1_hi, square2_lo, square2_hi must be
//                   page aligned. Each table are 512 bytes. Total 2kb.    
//                                                                         
// Table generation: I:0..511                                              
//                   square1_lo = <((I*I)/4)                               
//                   square1_hi = >((I*I)/4)                               
//                   square2_lo = <(((I-255)*(I-255))/4)                   
//                   square2_hi = >(((I-255)*(I-255))/4)                   
multiply_8bit_unsigned:                                              
          bcc sm0
          lda T1
          sta sm1+1
          sta sm3+1
          eor #$ff
          sta sm2+1
          sta sm4+1
sm0:      ldx T2
          sec
sm1:      lda square1_lo,x
sm2:      sbc square2_lo,x
          sta PRODUCT+0
sm3:      lda square1_hi,x
sm4:      sbc square2_hi,x
          sta PRODUCT+1   
          rts

// Description: Signed 8-bit multiplication with signed 16-bit result.
//                                                                    
// Input: 8-bit signed value in T1                                    
//        8-bit signed value in T2                                    
//        Carry=0: Re-use T1 from previous multiplication (faster)    
//        Carry=1: Set T1 (slower)                                    
//                                                                    
// Output: 16-bit signed value in PRODUCT                             
//                                                                    
// Clobbered: PRODUCT, X, A, C                                        
multiply_8bit_signed:
          jsr multiply_8bit_unsigned

          // Apply sign (See C=Hacking16 for details).
          lda T1
          bpl sm0_8
          sec
          lda PRODUCT+1
          sbc T2
          sta PRODUCT+1
sm0_8:
          lda T2
          bpl sm1_8
          sec
          lda PRODUCT+1
          sbc T1
          sta PRODUCT+1
sm1_8:
          rts

// Description: Unsigned 16-bit multiplication with unsigned 32-bit result.
//                                                                         
// Input: 16-bit unsigned value in T1                                      
//        16-bit unsigned value in T2                                      
//        Carry=0: Re-use T1 from previous multiplication (faster)         
//        Carry=1: Set T1 (slower)                                         
//                                                                         
// Output: 32-bit unsigned value in PRODUCT                                
//                                                                         
// Clobbered: PRODUCT, X, A, C                                             
//                                                                         
// Allocation setup: T1,T2 and PRODUCT preferably on Zero-page.            
//                   square1_lo, square1_hi, square2_lo, square2_hi must be
//                   page aligned. Each table are 512 bytes. Total 2kb.    
//                                                                         
// Table generation: I:0..511                                              
//                   square1_lo = <((I*I)/4)                               
//                   square1_hi = >((I*I)/4)                               
//                   square2_lo = <(((I-255)*(I-255))/4)                   
//                   square2_hi = >(((I-255)*(I-255))/4)                   
multiply_16bit_unsigned:
          // <T1 * <T2 = AAaa                                        
          // <T1 * >T2 = BBbb                                        
          // >T1 * <T2 = CCcc                                        
          // >T1 * >T2 = DDdd                                        
          //                                                         
          //       AAaa                                              
          //     BBbb                                                
          //     CCcc                                                
          // + DDdd                                                  
          // ----------                                              
          //   PRODUCT!                                              

          // Setup T1 if changed
          bcc m0_16
          lda T1+0
          sta sm1a+1
          sta sm3a+1
          sta sm5a+1
          sta sm7a+1
          eor #$ff
          sta sm2a+1
          sta sm4a+1
          sta sm6a+1
          sta sm8a+1
          lda T1+1
          sta sm1b+1
          sta sm3b+1
          sta sm5b+1
          sta sm7b+1
          eor #$ff
          sta sm2b+1
          sta sm4b+1
          sta sm6b+1
          sta sm8b+1
m0_16:
          // Perform <T1 * <T2 = AAaa
          ldx T2+0
          sec
sm1a:     lda square1_lo,x
sm2a:     sbc square2_lo,x
          sta PRODUCT+0
sm3a:     lda square1_hi,x
sm4a:     sbc square2_hi,x
          sta _AA+1

          // Perform >T1_hi * <T2 = CCcc
          sec
sm1b:     lda square1_lo,x
sm2b:     sbc square2_lo,x
          sta _cc+1
sm3b:     lda square1_hi,x
sm4b:     sbc square2_hi,x
          sta _CC+1

          // Perform <T1 * >T2 = BBbb
          ldx T2+1
          sec
sm5a:     lda square1_lo,x
sm6a:     sbc square2_lo,x
          sta _bb+1
sm7a:     lda square1_hi,x
sm8a:     sbc square2_hi,x
          sta _BB+1

          // Perform >T1 * >T2 = DDdd
          sec
sm5b:     lda square1_lo,x
sm6b:     sbc square2_lo,x
          sta _dd+1
sm7b:     lda square1_hi,x
sm8b:     sbc square2_hi,x
          sta PRODUCT+3

          // Add the separate multiplications together
          clc
_AA:      lda #0
_bb:      adc #0
          sta PRODUCT+1
_BB:      lda #0
_CC:      adc #0
          sta PRODUCT+2
          bcc m1_16
          inc PRODUCT+3
          clc                                    
m1_16:                                          
_cc:      lda #0
          adc PRODUCT+1
          sta PRODUCT+1
_dd:      lda #0
          adc PRODUCT+2
          sta PRODUCT+2
          bcc m2_16
          inc PRODUCT+3
m2_16:
          rts

// Description: Signed 16-bit multiplication with signed 32-bit result.
//                                                                     
// Input: 16-bit signed value in T1                                    
//        16-bit signed value in T2                                    
//        Carry=0: Re-use T1 from previous multiplication (faster)     
//        Carry=1: Set T1 (slower)                                     
//                                                                     
// Output: 32-bit signed value in PRODUCT                              
//
// Clobbered: PRODUCT, X, A, C
multiply_16bit_signed:
          jsr multiply_16bit_unsigned

          // Apply sign (See C=Hacking16 for details).
          lda T1+1
          bpl m0_s_16
          sec
          lda PRODUCT+2
          sbc T2+0
          sta PRODUCT+2
          lda PRODUCT+3
          sbc T2+1
          sta PRODUCT+3
m0_s_16:
          lda T2+1
          bpl m1_s_16
          sec
          lda PRODUCT+2
          sbc T1+0
          sta PRODUCT+2
          lda PRODUCT+3
          sbc T1+1
          sta PRODUCT+3
m1_s_16:
          rts

// divisor:         .byte 0,0           // AKA the number that dividend is divided by
// dividend:                            // AKA the number to be divided
// result:          .byte 0,0           // the routine uses this to derive the calculated output.
// remainder:       .byte 0,0
// result = dividend ;save memory by reusing divident to store the result

divide_16_bit:
          lda #0                        // preset remainder to 0
          sta remainder
          sta remainder+1
          ldx #16                       // repeat for each bit: ...

divloop:  asl dividend                  // dividend lb & hb*2, msb -> Carry
          rol dividend+1      
          rol remainder                 // remainder lb & hb * 2 + msb from carry
          rol remainder+1
          lda remainder
          sec
          sbc divisor                   // substract divisor to see if it fits in
          tay                           // lb result -> Y, for we may need it later
          lda remainder+1
          sbc divisor+1
          bcc skip                      // if carry=0 then divisor didn't fit in yet

          sta remainder+1               // else save substraction result as new remainder,
          sty remainder       
          inc result                    //and INCrement result cause divisor fit in 1 times

skip:     dex
          bne divloop         
          rts

// SIGNED 16-BIT DIVISION ROUTINE
// V FLAG IS RETURNED SET IF ZERO DIVIDE OCCURS
//
// THIS ROUTINE COMPUTES (DIVEND,PARTIAL)/DIVEND
// AS WELL AS (DIVEND,PARTIAL) MOD DIVEND
// URL: http://www.easy68k.com/paulrsm/6502/HYDE6502.TXT
//
// Input:           signed 16 bit number in divend, divend+1
// Output:          signed 16 bit number in result, result+1
// 
// How to use: 
// 
/* [test signed 16 bit division] ---------------------------------------------
          lda #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          lda #<-200
          sta divend
          lda #>-200
          sta divend+1
          lda #<10
          sta divsor
          lda #>10
          sta divsor+1
          jsr signed_divide_16_bit

          lda result2
          sta calc_intersect_temp_5_low
          lda result2+1
          sta calc_intersect_temp_5_high
// [test signed 16 bit division] --------------------------------------------- */
signed_divide_16_bit:
          pha
          lda divend+1                  // check sign bits
          eor divsor+1

          and #$80
          sta sign
          jsr dabs1                     // absolute value of divsor
          jsr dabs2                     // absolute value of divend
          jsr usdiv                     // compute unsigned division
          lda divend                    // check for zero divide
          and divend+1
          cmp #$ff
          beq ovrflw
          lda sign                      // sign if result must be
          bpl sdiv1                     // negative
          jsr divneg                    // reset result to a signed negative number
sdiv1:

          lda divend 
          sta result2
          lda divend+1
          sta result2+1
          lda partial 
          sta modulo 
          lda partial+1
          sta modulo+1

          clv                           // no zero division
          pla
          rts

ovrflw:
          bit setovr                    // set overflow flag
          pla
          rts
// reset sign; e.g. number was negative, so convert to two's complement negative number
divneg:   sec
          lda #$0
          sbc divend
          sta divend
          lda #$0
          sbc divend+1
          sta divend+1
          rts
// abs(divsor)
dabs1:    lda divsor+1
          bpl dabs12
          sec
          lda #$0
          sbc divsor
          sta divsor
          lda #$0
          sbc divsor+1
          sta divsor+1
dabs12:   rts

// abs(divend)
dabs2:    lda divend+1
          bpl dabs22
          sec
          lda #$0
          sbc divend
          sta divend
          lda #$0
          sbc divend+1
          sta divend+1
dabs22:   rts

// unsigned 16-bit division
// computes (divend,partial) / divsor
// (i.e., 32 bits divided by 16 bits)
//
// How to use: 
//
/* [test unsigned 16 bit division] ---------------------------------------------
          lda #<195
          sta divend
          lda #>195
          sta divend+1
          lda #<24
          sta divsor
          lda #>24
          sta divsor+1
          lda #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          sta partial                   // 16x16 bit caclulatons - set to #0
          jsr usdiv

          lda divend 
          sta result2
          lda divend+1
          sta result2+1
          lda partial 
          sta modulo 
          lda partial+1
          sta modulo+1
// [test unsigned 16 bit division] --------------------------------------------- */
usdiv:
          pha
          tya
          pha
          txa
          pha

          ldy #$10                      // set up for 16 bits
usdiv2:
          asl divend
          rol divend+1
          rol partial
          rol partial+1
          sec                           // leave divend mod divsor
          lda partial                   // in partial
          sbc divsor
          tax
          lda partial+1
          sbc divsor+1
          bcc usdiv3
          stx partial
          sta partial+$1
          inc divend

usdiv3:
          dey
          bne usdiv2

          pla
          tax
          pla
          tay
          pla
          rts




// usmul- unsigned 16-bit multiplication.
//        32 bit result is returned in locations
//        (mulplr, partial).
//
//
/* [test unsigned 16 bit multiplication] ---------------------------------------------
          lda #<25
          sta mulplr
          lda #>25
          sta mulplr+1
          lda #<66
          sta mulcnd
          lda #>66
          sta mulcnd+1
          lda #$0                       // must set partial to zero
          sta partial
          sta partial+1
          jsr usmul                     // perform the multiplication
          lda mulplr                    // move product to result
          sta result
          lda mulplr+1
          sta result+1
// [test unsigned 16 bit multiplication] --------------------------------------------- */
usmul16bit:
          pha
          tya
          pha
usmul1:   ldy #$10                      // set up for 16-bit multiply
usmul2:   lda mulplr                    // test l.o. bit to see if set
          lsr
          bcc usmul4
          clc                           // l.o. bit set, add mulcnd to
          lda partial                   //partial product
          adc mulcnd
          sta partial
          lda partial+1
          adc mulcnd+1
          sta partial+1
          // shift result into mulplr and get the next bit
          // of the multiplier into the low!order bit of
          // mulplr
usmul4:   ror partial+$1
          ror partial
          ror mulplr+$1
          ror mulplr
          // see if done yet
          dey
          bne usmul2
          pla
          tay
          pla
          rts


// signed 16-bit multiplication
/* [test signed 16 bit multiplication] ---------------------------------------------
          lda #<-25
          sta mulplr
          lda #>-25
          sta mulplr+1
          lda #<66
          sta mulcnd
          lda #>66
          sta mulcnd+1
          lda #$0                       // must set partial to zero
          sta partial
          sta partial+1
          jsr smul16bit                 // perform the multiplication
          lda mulplr                    // move product to result
          sta result
          lda mulplr+1
          sta result+1
// [test signed 16 bit multiplication] --------------------------------------------- */
smul16bit:
          pha
          tya
          pha

          lda mulcnd+1                  // test sign bits
          eor mulplr+1                  // to see if h.o bits are unequ
          and #$80
          sta sign                      // save sign status
          jsr abs1                      // take absolute value of mulplr
          jsr abs2                      // take absolute value of mulcnd
          jsr usmul16bit                // unsigned multiply
          lda sign                      // test sign flag
          bpl smul1                     // if not set, result is correct
          jsr negate                    // negate result

smul1:    pla
          tay
          pla
          rts

abs1:     lda mulplr+1                  // see if negative
          bpl abs12

negate:
          sec                           // negate mulplr
          lda #$0
          sbc mulplr
          sta mulplr
          lda #$0
          sbc mulplr+1
          sta mulplr+1

abs12:    rts

abs2:     lda mulcnd+1                  // see if negative
          bpl abs22
          sec                           // negate mulcnd
          lda #$0
          sbc mulcnd
          sta mulcnd
          lda #$0
          sbc mulcnd+1
          sta mulcnd+1
abs22:    rts

// ========================================================================
// subroutine: signed divide by offset 64 (multiplier8, sum8) 
divide_signed:
     lda #$00
     sta n_flag_divs

     lda multiplier8
     bpl skip_comp_divide_signed

     sec 
     lda #$00
     sbc sum8
     sta sum8
     lda #$00
     sbc multiplier8
     sta multiplier8          // takes complement of product 

     lda #$01
     sta n_flag_divs          // quotient will be negative 

skip_comp_divide_signed:
     lda sum8
     sta $fe             // shift = $fe, holds bits to recover
     lda multiplier8
     sta sum8
     lda #$00
     sta multiplier8          // /256

     asl $fe
     rol sum8
     rol multiplier8          // *2 => /256 * 2 = /128
     asl $fe
     rol sum8
     rol multiplier8          // *2 => /128 * 2 = /64


     lda n_flag_divs 
     bne comp_quotient        // if 8 bit result must be negative ,take complement 

     rts 

comp_quotient:
     sec
     lda #$00
     sbc sum8
     sta sum8

     rts 
// ========================================================================


// ========================================================================
// subroutine: signed divide by offset 64 (prod, prod+1) 
divide_prod_signed:
     lda #$00
     sta n_flag_divs

     lda prod
     bpl skip_comp_divide_signed2    

     sec 
     lda #$00
     sbc prod+1 
     sta prod+1 
     lda #$00
     sbc prod
     sta prod       // takes complement of product 

     lda #$01
     sta n_flag_divs     // quotient will be negative 
                
skip_comp_divide_signed2:
     lda prod+1
     sta $fe             // shift = $fe, holds bits to recover
     lda prod 
     sta prod+1
     lda #$00
     sta prod            // /256

     asl $fe
     rol prod+1
     rol prod            // *2 => /256 * 2 = /128
     asl $fe
     rol prod+1
     rol prod            // *2 => /128 * 2 = /64

     // a bit faster than using lsr and ror instructions 

     lda n_flag_divs 
     bne comp_quotient2  // if 8 bit result must be negative ,take complement 

     rts 


comp_quotient2:
     lda #$00
     sbc prod+1
     sta prod+1

     rts 
// ========================================================================


// ========================================================================
// subroutine: signed 8 bit multiply (used for rotations and projections)
multiply_ab8:
     lda #$00
     sta sum8

     sta multiplicand_sign8
     // multiplicand8 sign positive
     sta multiplier_sign8     // multiplier8 sign positive

     ldx #8              // number of bits

     lda multiplicand8        // checks sign on high byte - first round A = 63 or %0011 1111
     bpl skip_multiplicand_comp8   // %0011 1111 so high bit = 0 and we do not branch

     sec            // set carry
     lda #<256           // A = %0000 0000 - or 'zero'
     sbc multiplicand8        // 0 - 63
     sta multiplicand8        // takes complement of multiplicand8 - stores mutltiplican8 = 63

     inc multiplicand_sign8   // and set sign to negative
     // multiplicand8 sign set to negative
                
skip_multiplicand_comp8:

     lda multiplier8          // A = 221 or %1101 1101 so high bit set and number is neg
     bpl loop8           // checks sign on high byte 

     sec

     lda #<256
     sbc multiplier8
     sta multiplier8          // takes complement of multiplier8 

     inc multiplier_sign8 
          // multiplier8 sign set to negative

// fast multiply 
loop8:
     lda #>square_low
     sta mod12+2
     lda #>square_high
     sta mod22+2

     clc
     lda multiplicand8
     adc multiplier8
     bcc skip_inc

     inc mod12+2
     inc mod22+2
      
skip_inc:
     tax

     sec
     lda multiplicand8
     sbc multiplier8             
     bcs no_diff_fix

     sec
     lda multiplier8
     sbc multiplicand8
                
no_diff_fix:
     tay

     sec
mod12:
     lda square_low,x 
     sbc square_low,y
     sta sum8

mod22:
     lda square_high, x
     sbc square_high, y
     sta multiplier8

     // multiplier8 is high byte, sum8 is low byte 
     // sign of product evaluation

     lda multiplicand_sign8
     eor multiplier_sign8         

     beq skip_product_complement8 
     // if product is positive, skip product complement

     sec
     lda #< 65536
     sbc sum8
     sta sum8
     lda #> 65536
     sbc multiplier8
     sta multiplier8     // takes 2 complement of product (16 bit)

skip_product_complement8:
     rts


