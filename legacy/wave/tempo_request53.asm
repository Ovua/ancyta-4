bpm_request:
 call bpm_visible
 or ax,ax
 jz .done
 cmp word [bp+COUNT],0
 je .done
 cmp word [bp+STATUS],0
 jne .done
 call commit_number
 call zoom_reset
 mov word [bp+BPM_MANUAL],0
 mov word [bp+BPM_REQUEST],1
 mov word [bp+PENDING],1
 mov word [bp+APPROX],0
 mov word [bp+SCANKEY],0
 call redraw
.done:
 jmp input_wait
