// fast line draw
linedraw: {
          /* ------------------------------------------------------------------------------------------------
          // variables past through zero page, and using corrected variables for x & y line coordinates:
          .const x1 = r0
          .const y1 = r1
          .const x2 = r2
          .const y2 = r3

          // variables that are being altered within this routine:
          .const dx = r4      // delta x
          .const dy = r5      // delta y
          .const xi = r5+1    // l/r flag
          .const yi = r6      // u/d flag
          .const base = r7    // base of pixel addr
          .const m = r6+1     // pixel mask
          .const c = r8       // count
          .const r = r9
          ------------------------------------------------------------------------------------------------ */

          ldx #0              // xinc=right
          ldy #0              // yinc=down
          lda x2              // calculate dx=x2-x1
          sec
          sbc x1
          sta dx
          lda x2+1
          sbc x1+1
          sta dx+1
          bcs dr1
          dex                 // dx<0, xinc=left
          lda #1
          sbc dx
          sta dx
          lda #0
          sbc dx+1
          sta dx+1
dr1:      lda y2              // dy=y2-y1
          sec
          sbc y1
          bcs dr2
          dey                 // dy<0, yinc=up
          eor #$ff            // dy=abs(dy)
          adc #1
dr2:      sta dy
          stx xi
          sty yi
          lda y1              // plot (x1,y1)
          and #7
          tay
          eor y1
          lsr
          lsr
          tax
          lda x1
          and #$f8
          adc lotab,x
          sta base            // save base
          lda hitab+1,x
          adc x1+1
          sta base+1
          lda x1
          and #7
          tax
          lda bitab,x
          sta m               // save mask
          ora (base),y
          sta (base),y
          lda dx+1
          bne dri
          lda dx              // (dx>=dy)
          cmp dy
          bcs dri
          jmp drii
dri:                          // case i -1<slope<1
          lda dx+1
          sta c+1             // c=dx
          lsr
          sta r+1             // r=dx/2
          lda dx
          sta c
          ror
          sta r
          lda c
          ora c+1
          beq dr9             // if single point
dr3:      lda xi
          bmi dr4
          lsr m               // right
          bcc dr5
          ror m
          lda base
          adc #8
          sta base
          bcc dr5
          inc base+1
          bne dr5
dr4:      asl m               // left
          bcc dr5
          rol m
          lda base
          sbc #7
          sta base
          bcs dr5
          dec base+1
dr5:      lda r               // r=r+dy
          clc
          adc dy
          sta r
          bcc dr6
          inc r+1
dr6:      sec
          sbc dx
          tax
          lda r+1
          sbc dx+1
          bcc dr8
          stx r               // r>=dx,
          sta r+1             // r=r-dx
          lda yi
          bmi dr7
          iny                 // down
          cpy #8
          bcc dr8
          ldy #0
          lda base
          adc #$3f
          sta base
          lda base+1
          adc #1
          bcc dr18
dr7:      dey                 // up
          bpl dr8
          ldy #7
          lda base
          sbc #$40
          sta base
          lda base+1
          sbc #1
dr18:     sta base+1
dr8:      lda (base),y
          ora m
          sta (base),y        // plot (x,y)
          dec c
          bne dr3
          dec c+1
          beq dr3             // next
dr9:      rts

drii:                         // -1>slope>1
          lda dy
          beq dr15            // single point
          sta c               // c=dy
          lsr
          sta r               // r=dy/2
dr10:     lda yi
          bmi dr11
          iny                 // down
          cpy #8
          bcc dr12
          ldy #0
          lda base
          adc #$3f
          sta base
          lda base+1
          adc #1
          bcc dr19
dr11:     dey                 // up
          bpl dr12
          ldy #7
          sec
          lda base
          sbc #$40
          sta base
          lda base+1
          sbc #1
dr19:     sta base+1
dr12:     ldx #0
          lda r               // r=r+dx
          clc
          adc dx
          sta r
          inx
          sec
dr16:     sbc dy
          bcs dr17
          dex
          beq dr14
dr17:     sta r               // r>=dy, r=r-dy
          lda xi
          bmi dr13
          lsr m               // right
          bcc dr14
          ror m
          lda base
          adc #8
          sta base
          bcc dr14
          inc base+1
          bne dr14
dr13:     asl m               // left
          bcc dr14
          rol m
          lda base
          sbc #7
          sta base
          bcs dr14
          dec base+1
dr14:     lda (base),y
          ora m
          sta (base),y        // plot (x,y)
          dec c
          bne dr10            // next
dr15:     rts
}

//// fast plot
///*
//variables that are passed through using zero page registers:
//.const xc = r0
//.const yc = r1
//
//// variables that are being altered within this routine:
//.const base =r7
//.const ptemp = r6+1
//*/
//iplot:
//          lda yc
//          and #7
//          sta ptemp
//          eor yc
//          lsr
//          lsr
//          tax
//          lda hitab+1,x
//          adc xc+1
//          sta base+1
//          lda lotab,x
//          sta base
//          lda xc
//          and #7
//          tax
//          eor xc
//          adc ptemp
//          tay
//          lda (base),y
//          ora bitab,x
//          sta (base),y
//          rts
//