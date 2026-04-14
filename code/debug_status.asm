// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
//  COMPILE TIME INFORMATION
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

//----------------------------------------------------------
// Print the music info while assembling
//----------------------------------------------------------
//.print ""
//.print "SID Data"
//.print "--------"
//.print "location=$"+toHexString(music.location)
//.print "init=$"+toHexString(music.init)
//.print "play=$"+toHexString(music.play)
//.print "songs="+music.songs
//.print "startSong="+music.startSong
//.print "size=$"+toHexString(music.size)
//.print "name="+music.name
//.print "author="+music.author
//.print "copyright="+music.copyright
//
//.print ""
//.print "Additional tech data"
//.print "--------------------"
//.print "header="+music.header
//.print "header version="+music.version
//.print "flags="+toBinaryString(music.flags)
//.print "speed="+toBinaryString(music.speed)
//.print "startpage="+music.startpage
//.print "pagelength="+music.pagelength

//----------------------------------------------------------
// Print the screen & bitmap info while assembling
//----------------------------------------------------------
.print ""
.print "Bitmap buffer data : Screen buffer #1"
.print "--------------------"
.print "vic_bank #1: " + toHexString(vic_bank_2)
.print "vic_base #1: " + toHexString(vic_base_2)
.print "screen_memory #1: " + toHexString(screen_memory_2)
.print "bitmap_address #1: " + toHexString(bitmap_address_2)

.print ""
.print "Bitmap buffer data : Screen buffer #2"
.print "--------------------"
.print "vic_bank #2: " + toHexString(vic_bank_3)
.print "vic_base #2: " + toHexString(vic_base_3)
.print "screen_memory #2: " + toHexString(screen_memory_3)
.print "bitmap_address #2: " + toHexString(bitmap_address_3)





