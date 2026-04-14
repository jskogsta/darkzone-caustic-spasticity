/* +---------------------------------------------------------------+
   Demo part 1 : Startup from when the user loads and does "Run"

   This is the first part of the demo which transitions from the 
   starup screen where the user loads and run's the demo. 
   +---------------------------------------------------------------+ */

NumFLDLines: 			.byte 1

demo_section_part_1: {

	// store the current ghostbyte
	lda $3fff 				// get the current value in the ghostbyte for standard screen memory
	sta ghostbyte_demo_section_part_1
	// set the ghostbyte which will be used in the transition below by the VIC to black
	lda #$ff
	sta $3fff

	sei
loop1:
	bit $d011 				// Wait for new frame
	bpl loop1
loop4: 
	bit $d011
	bmi loop4

	lda #$1b 				// Set y-scroll to normal position (because we do FLD later on..)
	sta $d011

	jsr CalcNumLines 		// Call sinus substitute routine

	lda NumFLDLines
	cmp #199
	bcs end 	

	lda #$31 				// Want to start at the top of the screen - picking #$31 arbitrarily
wait_fld_position:
	cmp $d012
	bne wait_fld_position

	ldx NumFLDLines
	beq loop1 				// Skip if we want 0 lines FLD
loop2:
	lda $d012 				// Wait for beginning of next line
loop3:
	cmp $d012
	beq loop3

	clc 					// Do one line of FLD
	lda $d011
	adc #1
	and #7
	ora #$18
	sta $d011

	dex 					// Decrease counter
	bne loop2 				// Branch if counter not 0

	jmp loop1 				// Next frame
	jmp end

end:
	// we are done with the transition above, so lets persist back the ghostbyte
	lda ghostbyte_demo_section_part_1
	sta $3fff

	// lets set then the border and the main screen to black before moving on to the next section
	lda #BLACK
	sta border_color
	sta screen_color

	// set the switch to move on from this setup part to the next demo part
//	lda #%00000010
	lda #%10000000
	sta active_demo_part					// which demo part is active - starting on part 1

	rts
}

CalcNumLines: {
	lda NumFLDLines
	clc 
	adc #2
	sta NumFLDLines
	rts

}



