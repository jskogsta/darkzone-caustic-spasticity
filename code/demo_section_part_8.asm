/* +---------------------------------------------------------------+
   Demo part 8 : Display text screen with credits
   +---------------------------------------------------------------+ */


demo_section_part_8: {

	jsr colwash2      // jump to color cycling routine


//============================================================
//    some initialization and interrupt redirect setup
//============================================================

	sei        	 		// set interrupt disable flag

	ldy #$7f    		// $7f = %01111111
	sty $dc0d   		// Turn off CIAs Timer interrupts ($7f = %01111111)
	sty $dd0d   		// Turn off CIAs Timer interrupts ($7f = %01111111)
	lda $dc0d   		// by reading $dc0d and $dd0d we cancel all CIA-IRQs in queue/unprocessed
	lda $dd0d   		// by reading $dc0d and $dd0d we cancel all CIA-IRQs in queue/unprocessed

	lda #$01    		// Set Interrupt Request Mask...
	sta $d01a   		// ...we want IRQ by Rasterbeam (%00000001)

	lda $d011   		// Bit#0 of $d011 indicates if we have passed line 255 on the screen
	and #$7f    		// it is basically the 9th Bit for $d012
	sta $d011   		// we need to make sure it is set to zero for our intro.

	lda #<irq   		// point IRQ Vector to our custom irq routine
	ldx #>irq 
	sta $314    		// store in $314/$315
	stx $315   

	lda #$00    		// trigger first interrupt at row zero
	sta $d012

	cli                 // clear interrupt disable flag

	jsr init_screen     // clear the screen
	jsr text_part_1       // write lines of text

	jsr time_delay_5_second
	jsr init_screen     // clear the screen
	jsr text_part_2       // write lines of text

//	jsr time_delay_5_second
//	jsr init_screen     // clear the screen
//	jsr text_part_3       // write lines of text

	jsr time_delay_5_second
	jsr init_screen     // clear the screen
	jsr text_part_4       // write lines of text

	jsr time_delay_5_second
	jsr init_screen     // clear the screen
	jsr text_part_5       // write lines of text

	jsr time_delay_5_second
	jsr init_screen     // clear the screen
	jsr text_part_6       // write lines of text

	jsr time_delay_5_second
	jsr init_screen     // clear the screen
	jsr text_part_7       // write lines of text
	jsr time_delay_5_second

	// set the switch to move on from this setup part to the next demo part
	lda #%00000010
	sta active_demo_part					// which demo part is active - starting on part 1
	rts


}

//============================================================
//    custom interrupt routine
//============================================================

irq: {
	dec $d019        // acknowledge IRQ / clear register for next interrupt

	jsr colwash2      // jump to color cycling routine

	// iterate through the play routine
	jsr part_1_music.play 


	jmp $ea81        // return to kernel interrupt routine


	rts
}


//============================================================
// clear screen
// a loop instead of kernal routine to save cycles
//============================================================

init_screen:
	ldx #$00     // set X to zero (black color code)
	stx $d021    // set background color
	stx $d020    // set border color

clear:
	lda #$20     // #$20 is the spacebar Screen Code
	sta $0400,x  // fill four areas with 256 spacebar characters
	sta $0500,x 
	sta $0600,x 
	sta $06e8,x 
	lda #$00     // set foreground to black in Color Ram 
	sta $d800,x  
	sta $d900,x
	sta $da00,x
	sta $dae8,x
	inx           // increment X
	bne clear     // did X turn to zero yet?
	// if not, continue with the loop
	rts           // return from this subroutine

//============================================================
// write the two line of text to screen center
//============================================================

colwash2: {
	ldx #$27        // load x-register with #$27 to work through 0-39 iterations
	lda color_1+$27   // init accumulator with the last color from first color table

cycle1:
	ldy color_1-1,x   // remember the current color in color table in this iteration
	sta color_1-1,x   // overwrite that location with color from accumulator
	sta $d990,x     // put it into Color Ram into column x
	tya             // transfer our remembered color back to accumulator
	dex             // decrement x-register to go to next iteration
	bne cycle1      // repeat if there are iterations left
	sta color_1+$27   // otherwise store te last color from accu into color table
	sta $d990       // ... and into Color Ram
                          
colwash2:
	ldx #$00        // load x-register with #$00
	lda color_1_2+$27  // load the last color from the second color table

cycle2:
	ldy color_1_2,x    // remember color at currently looked color2 table location
	sta color_1_2,x    // overwrite location with color from accumulator
	sta $d9e0,x     // ... and write it to Color Ram
	tya             // transfer our remembered color back to accumulator 
	inx             // increment x-register to go to next iteraton
	cpx #$26        // have we gone through 39 iterations yet?
	bne cycle2      // if no, repeat
	sta color_1_2+$27  // if yes, store the final color from accu into color2 table
	sta $d9e0+$27   // and write it into Color Ram

	rts             // return from subroutine
}

//============================================================
// write the two line of text to screen center
//============================================================
text_part_1: {
	ldx #$00         // init X-Register with $00
loop_text:
	lda line1_1,x      // read characters from line1 table of text...
	sta $0590,x      // ...and store in screen ram near the center
	lda line1_2,x      // read characters from line1 table of text...
	sta $05e0,x      // ...and put 2 rows below line1

	inx 
	cpx #$28         // finished when all 40 cols of a line are processed
	bne loop_text    // loop if we are not done yet

	rts
}

text_part_2: {
	ldx #$00         // init X-Register with $00
loop_text:
	lda line2_1,x      // read characters from line1 table of text...
	sta $0590,x      // ...and store in screen ram near the center
	lda line2_2,x      // read characters from line1 table of text...
	sta $05e0,x      // ...and put 2 rows below line1

	inx 
	cpx #$28         // finished when all 40 cols of a line are processed
	bne loop_text    // loop if we are not done yet

	rts
}

//text_part_3: {
//	ldx #$00         // init X-Register with $00
//loop_text:
//	lda line3_1,x      // read characters from line1 table of text...
//	sta $0590,x      // ...and store in screen ram near the center
//	lda line3_2,x      // read characters from line1 table of text...
//	sta $05e0,x      // ...and put 2 rows below line1
//
//	inx 
//	cpx #$28         // finished when all 40 cols of a line are processed
//	bne loop_text    // loop if we are not done yet
//
//	rts
//}

text_part_4: {
	ldx #$00         // init X-Register with $00
loop_text:
	lda line4_1,x      // read characters from line1 table of text...
	sta $0590,x      // ...and store in screen ram near the center
	lda line4_2,x      // read characters from line1 table of text...
	sta $05e0,x      // ...and put 2 rows below line1

	inx 
	cpx #$28         // finished when all 40 cols of a line are processed
	bne loop_text    // loop if we are not done yet

	rts
}

text_part_5: {
	ldx #$00         // init X-Register with $00
loop_text:
	lda line5_1,x      // read characters from line1 table of text...
	sta $0590,x      // ...and store in screen ram near the center
	lda line5_2,x      // read characters from line1 table of text...
	sta $05e0,x      // ...and put 2 rows below line1

	inx 
	cpx #$28         // finished when all 40 cols of a line are processed
	bne loop_text    // loop if we are not done yet

	rts
}

text_part_6: {
	ldx #$00         // init X-Register with $00
loop_text:
	lda line6_1,x      // read characters from line1 table of text...
	sta $0590,x      // ...and store in screen ram near the center
	lda line6_2,x      // read characters from line1 table of text...
	sta $05e0,x      // ...and put 2 rows below line1

	inx 
	cpx #$28         // finished when all 40 cols of a line are processed
	bne loop_text    // loop if we are not done yet

	rts
}

text_part_7: {
	ldx #$00         // init X-Register with $00
loop_text:
	lda line7_1,x      // read characters from line1 table of text...
	sta $0590,x      // ...and store in screen ram near the center
	lda line7_2,x      // read characters from line1 table of text...
	sta $05e0,x      // ...and put 2 rows below line1

	inx 
	cpx #$28         // finished when all 40 cols of a line are processed
	bne loop_text    // loop if we are not done yet

	rts
}



// the two lines of text for color washer effect

line1_1:   .text " caustic spasticity (aka craptro v1.5!) "
line1_2:   .text " code by agnostic/dz  url: darkzone.no " 

line2_1:   .text " this should have been so much more.... "
line2_2:   .text " time got ahead of me.... apologies!!!! " 

//line3_1:   .text " need to start planning for a release @ "
//line3_2:   .text " flashback 2020 with a lot more stuff!! " 

line4_1:   .text " artistic commentary: ps0ma/dz          " 
line4_2:   .text " moral support: crew mates from norway! "

line5_1:   .text " sid: hsvc by unknown composer          "
line5_2:   .text " text code: quick rip from dustlayer!   "

line6_1:   .text " syntax 2019                            "
line6_2:   .text "                   melbourne/australia  "

line7_1:   .text " enjoy . the . party                    "
line7_2:   .text "                         .. moving on!  "

line8_1:   .text " And we are done .. way too fast ..     "
line8_2:   .text "                         C U @ FB2020!  "


//============================================================
// color data table
// first 9 rows (40 bytes) are used for the color washer
// on start the gradient is done by byte 40 is mirroed in byte 1, byte 39 in byte 2 etc... 
//============================================================

color_1:
	.byte $09,$09,$02,$02,$08 
	.byte $08,$0a,$0a,$0f,$0f 
	.byte $07,$07,$01,$01,$01 
	.byte $01,$01,$01,$01,$01 
	.byte $01,$01,$01,$01,$01 
	.byte $01,$01,$01,$07,$07 
	.byte $0f,$0f,$0a,$0a,$08 
	.byte $08,$02,$02,$09,$09 

color_1_2:
	.byte $09,$09,$02,$02,$08 
	.byte $08,$0a,$0a,$0f,$0f 
	.byte $07,$07,$01,$01,$01 
	.byte $01,$01,$01,$01,$01 
	.byte $01,$01,$01,$01,$01 
	.byte $01,$01,$01,$07,$07 
	.byte $0f,$0f,$0a,$0a,$08 
	.byte $08,$02,$02,$09,$09 


