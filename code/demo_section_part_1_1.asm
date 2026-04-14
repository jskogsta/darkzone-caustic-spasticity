/* +---------------------------------------------------------------+
   Demo part 1 : Startup from when the user loads and does "Run"

   This is the first part of the demo which transitions from the 
   starup screen where the user loads and run's the demo. 
   +---------------------------------------------------------------+ */

yscroll: .byte 0

demo_section_part_1: {

	WaitForSpace()

	inc yscroll

	lda #7
	cmp yscroll
	beq update_screen

	lda $d011                                    // $d011 is a VIC-II control register which contains the vertical scroll value
	and #$F8                                     // v-scroll is the lower 3 bits, so mask them off
	clc                                          // clear carry flag
	adc yscroll                                  // add yscroll (value always fits inside the lower 3 bits)
	sta $d011
  
	jmp end    
        
update_screen:
	lda #0                                       // reset xscroll
	sta yscroll

//	jsr screen_shift                             // shift contents of screen RAM left by 1 byte
//	jsr color_shift                              // and same with color RAM
//	jsr level_render_last_col                    // draw new column at right edge of screen
//	jmp irq_handler_exit


//	// IRQ setup - part 2
//	sei
//	// This causes the CPU to see RAM instead of KERNAL and
//	// BASIC ROM at $E000-$FFFF and $A000-$BFFF respectively.
//	//
//	// This causes the CPU to see RAM everywhere except for
//	// $D000-$E000, where the VIC-II, SID, CIA's etc are located.
//	lda #$35
//	sta $01
//	// Setup raster IRQ
//	SetupIRQ(irq_part1_0, part_1_irq0line, false)
//	cli

end:
	rts
}


// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
//  IRQ Setup
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

//
// For the vector double buffering technique to be working we have to verride the normal runtime IRQ's in the C64. Else we get flickering
// and bit distortion in the (line) drawing routines. Either way - we need IRQ's setup for music and other things, but just noting this as
// the first time I ran it without IRQ's set up, I could not understand why there was bit distortions in the drawing routines, but that was
// fixed when adding in custom IRQ handlers.
//
irq_part1_0: {
	irq_start(end)





//	dec $d019 					// set interrupt handled flag
//	lda xscroll                                  
//	bne *+5 					// if xscroll != 0, skip next line
//								// if we're on the last screen draw before swapping, 
//								// copy top half of color RAM behind the beam 
//	jsr color_shift_upper


	irq_end(irq_part1_1, part_1_irq1line)
end:
	rti
}

irq_part1_1: {
	irq_start(end)


	irq_end(irq_part1_2, part_1_irq2line)
end:
}

// Stable raster IRQ for color bars
irq_part1_2: {
	double_irq(end, irq_part1_3)

irq_part1_3:


	irq_end(irq_part1_0, part_1_irq0line)
end:
}
