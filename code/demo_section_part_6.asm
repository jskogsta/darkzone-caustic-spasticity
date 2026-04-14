/* +---------------------------------------------------------------+
   Demo part 3 : We need to transition into the first part of the demo

   This section transitions from the wiped black screen to the screen
   where the logo is fully visible and we can start moving in the
   Darkzone text rotating underneath it. 
   +---------------------------------------------------------------+ */


demo_section_part_6: {

	SwitchVICBank(vic_bank_3)
	SetHiresBitmapMode()
	SetScreenMemory(screen_memory_3 - vic_base_3)
	SetBitmapAddress(bitmap_address_3 - vic_base_3)

	// Clear out both screen & color buffers
	// No need to clear out the buffers as this was done in the initial setup of the intro.. as we wanted to remove any flickering.. 

	FillScreenMemory(screen_memory_2, $f0)
	FillScreenMemory(screen_memory_3, $f0)


	// Lets copy the bitmap into the primary screen buffer. We will need that loaded for the vector part.. 
	CopyBitmap(Bitmap, bitmap_address_2)
	CopyScreenMemory(Colors, screen_memory_2)
	// As we are going to gradually populate the logo in the secondary (but currently visible) screen buffer.. we want that cleared.. 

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
//	//SetupIRQ(irq_part6_0, part_6_irq0line, false)
//	cli

	// Lets copy in line by line the logo - we have generated 0-199 unique "random" numbers, which we can loop through..
	// We know that in hires mode there are 40 columns, where each byte represent 8 pixels on screen. We are going to use the approach
	// where we use a pre-calc table to index reference the (source) and (destination), and we are going to loop through 40 bytes for
	// each line. This approach uses a fair bit of memory, but hopefully we have enough to play with .. 
	// Based on the plotting routine on Codebase64 given on URL: https://codebase64.org/doku.php?id=base:dots_and_plots

	ldy #0
	sty Random200Numbers_Active 					// store the active line number that the sub routine will pick up and use to copy the logo line

copy_another_line:

	// lets load the line number reference (we are counting down from 199 to 0 here, which will be used to pick up a number from a randomized line list next)
	ldy Random200Numbers_Active

	// lets use the reference number to pick the actual line number that we will copy next.. this list is randomized on every compile
	lda Random200Numbers,y
	tay

	// Source: Set up the ZP reference for the DZ logo which resides in memory somewhere
	lda Copy_Logo_Y_Table_Lo,y
	sta Copy_Logo_Y_Lo
	lda Copy_Logo_Y_Table_Hi,y
	sta Copy_Logo_Y_Hi

	// Destination: Set up the ZP reference for the current screen buffer that is displayed
	lda Copy_Bitmap_Y_Table_Lo,y
	sta Copy_Bitmap_Y_Lo
	lda Copy_Bitmap_Y_Table_Hi,y
	sta Copy_Bitmap_Y_Hi

	// Source: Set up the ZP reference for the DZ logo's COLORS which resides in memory somewhere
	//.const Copy_Logo_Colors_Y_Lo=$6a
	//.const Copy_Logo_Colors_Y_Hi=$6b
	//.const Copy_Logo_Colors_X_Lo=$6c
	//.const Copy_Logo_Colors_X_Hi=$6d

	// Source: Set up the ZP reference for the current screen buffer's COLORS which resides in memory somewhere
	//.const Copy_Bitmap_Colors_Y_Lo=$6e
	//.const Copy_Bitmap_Colors_Y_Hi=$6f
	//.const Copy_Bitmap_Colors_X_Lo=$70
	//.const Copy_Bitmap_Colors_X_Hi=$71

	// We are copying 40 bytes across the x-axis - hence lets set x=40 and dex to zero and test
	ldx #0

copy_more_line_bytes:

	// We now need to populate the ZP pointers for the X-value. These are the same offsets for every X value on any Y line. 
	// We have to then add the lo/hi byte to the Y starting address for every byte, which then has the correct pointer that we
	// need to use to find the right byte in the buffer .. 
	//.const Copy_Logo_X_Lo=$54
	//.const Copy_Logo_X_Hi=$55
	//.const Copy_Bitmap_X_Lo=$58
	//.const Copy_Bitmap_X_Hi=$59

	ldy Copy_Bitmap_X_Table_Lo,x 
	sty num1lo
	ldy Copy_Bitmap_X_Table_Hi,x 
	sty num1hi
	ldy Copy_Bitmap_Y_Lo
	sty num2lo
	ldy Copy_Bitmap_Y_Hi
	sty num2hi
	jsr add_16_bit
	ldy resultlo
	sty Copy_Bitmap_X_Lo
	ldy resulthi
	sty Copy_Bitmap_X_Hi

	ldy Copy_Logo_X_Table_Lo,x 
	sty num1lo
	ldy Copy_Logo_X_Table_Hi,x 
	sty num1hi
	ldy Copy_Logo_Y_Lo
	sty num2lo
	ldy Copy_Logo_Y_Hi
	sty num2hi
	jsr add_16_bit
	ldy resultlo
	sty Copy_Logo_X_Lo
	ldy resulthi
	sty Copy_Logo_X_Hi
	// we now have both the logo and bitmap pointers updated for the current X value and we can proceed with copying the byte

	// we need to put in a delay here, or else it will transition in too fast.. 
	//jsr time_delay_1

	lda (Copy_Logo_X_Lo),y
	sta (Copy_Bitmap_X_Lo),y 

	// lets decrement the X byte that we are copying in.. when we get to 0 we have completed copying a line and we move on
	inx 
	cpx #40
	bne copy_more_line_bytes

	// we need to put in a delay here, or else it will transition in too fast.. 
	jsr time_delay_1

	inc Random200Numbers_Active
	ldx Random200Numbers_Active
	cpx #200
	bcc copy_another_line 

	// Lets copy in the original bitmap into the other screen buffer, so when we use double buffer.. we have no issues
	CopyBitmap(bitmap_address_3, bitmap_address_2)

	// Have to fill the screen color memory to make sure that both the logo and the vector text rotations are colored correctly
	FillScreenMemory(screen_memory_2, $f0)
	FillScreenMemory(screen_memory_3, $f0)

	// set the switch to move on from this setup part to the next demo part
	lda #%01000000
	sta active_demo_part					// which demo part is active - starting on part 1

	rts
}

.var numberList = List()
.for (var i = 0; i < 200; i++) {
	.eval numberList.add(i)
}

.var shuffleNumberList = numberList.shuffle()

Random200Numbers:
	.for (var i = 0; i < 200; i++) {
		.byte shuffleNumberList.get(i)
	}
Random200Numbers_Active: 	.byte 0
Random200Numbers_Counter: 	.byte 0


// --------------------------------------------------------------------------------------------------------------------------------------------
// e000: bitmap copy routine data. Used to create reference tables to identify the bitmap & screen address to copy
// --------------------------------------------------------------------------------------------------------------------------------------------

Copy_Bitmap_X_Table_Hi:	.fill 40, >floor(i*8)
Copy_Bitmap_X_Table_Lo:	.fill 40, <floor(i*8)
Copy_Bitmap_Y_Table_Hi:	.fill 200, >bitmap_address_3+[320*floor(i/8)]+[i&7]
Copy_Bitmap_Y_Table_Lo:	.fill 200, <bitmap_address_3+[320*floor(i/8)]+[i&7]

//// Screen memory is 40 * 25 = 1000 bytes ($3E8 bytes)
//Copy_Bitmap_Color_X_Table_Hi:	.fill 40, >floor(i*8)
//Copy_Bitmap_Color_X_Table_Lo:	.fill 40, <floor(i*8)
//Copy_Bitmap_Color_Y_Table_Hi:	.fill 25, >screen_memory_3+[320*floor(i/8)]+[i&7]
//Copy_Bitmap_Color_Y_Table_Lo:	.fill 25, <screen_memory_3+[320*floor(i/8)]+[i&7]

// --------------------------------------------------------------------------------------------------------------------------------------------
// Logo: bitmap copy routine data. Used to create reference tables to identify the bitmap & screen address to copy
// --------------------------------------------------------------------------------------------------------------------------------------------

Copy_Logo_X_Table_Hi:		.fill 40, >floor(i*8)
Copy_Logo_X_Table_Lo:		.fill 40, <floor(i*8)
Copy_Logo_Y_Table_Hi:		.fill 200, >Bitmap+[320*floor(i/8)]+[i&7]
Copy_Logo_Y_Table_Lo:		.fill 200, <Bitmap+[320*floor(i/8)]+[i&7]


