; Pulse from word 0 to word 254. Each page visits its jump words
; in a different modular stride, then falls into the next page.
; X = Y = 1, OSR empty, ISR empty: !isrf is true, and changing any
; one condition bit makes it false. No jump targets its successor.
        set pins, 0
        set x, 1
        set y, 1

; Page 0, stride 7.
        jmp !isrf 10
        jmp !isrf 11
        jmp !isrf 12
        jmp !isrf 13
        jmp !isrf 14 [1]
        jmp !isrf 15
        jmp !isrf 16
        jmp !isrf 17
        jmp !isrf 18 [2]
        jmp !isrf 19
        jmp !isrf 20
        jmp !isrf 21
        jmp !isrf 22 [3]
        jmp !isrf 23
        jmp !isrf 24
        jmp !isrf 25
        jmp !isrf 26 [4]
        jmp !isrf 27
        jmp !isrf 28
        jmp !isrf 29
        jmp !isrf 30 [5]
        jmp !isrf 31
        jmp !isrf 32
        jmp !isrf 33
        jmp !isrf 34 [6]
        jmp !isrf 35
        jmp !isrf 36
        jmp !isrf 37
        jmp !isrf 38 [7]
        jmp !isrf 39
        jmp !isrf 40
        jmp !isrf 41
        jmp !isrf 42 [8]
        jmp !isrf 43
        jmp !isrf 44
        jmp !isrf 45
        jmp !isrf 46 [9]
        jmp !isrf 47
        jmp !isrf 48
        jmp !isrf 49
        jmp !isrf 50 [10]
        jmp !isrf 51
        jmp !isrf 52
        jmp !isrf 53
        jmp !isrf 54 [11]
        jmp !isrf 55
        jmp !isrf 56
        jmp !isrf 57
        jmp !isrf 58 [12]
        jmp !isrf 59
        jmp !isrf 60
        jmp !isrf 61
        jmp !isrf 62 [13]
        jmp !isrf 63
        jmp !isrf 4
        jmp !isrf 5
        jmp !isrf 6 [14]
        jmp !isrf 7
        jmp !isrf 8
        jmp !isrf 9
        set page, 1

; Page 1, stride 13.
        jmp !isrf 13
        jmp !isrf 14
        jmp !isrf 15
        jmp !isrf 16
        jmp !isrf 17
        jmp !isrf 18
        jmp !isrf 19
        jmp !isrf 20 [1]
        jmp !isrf 21
        jmp !isrf 22
        jmp !isrf 23
        jmp !isrf 24 [2]
        jmp !isrf 25
        jmp !isrf 26
        jmp !isrf 27
        jmp !isrf 28 [3]
        jmp !isrf 29
        jmp !isrf 30
        jmp !isrf 31
        jmp !isrf 32 [4]
        jmp !isrf 33
        jmp !isrf 34
        jmp !isrf 35
        jmp !isrf 36 [5]
        jmp !isrf 37
        jmp !isrf 38
        jmp !isrf 39
        jmp !isrf 40 [6]
        jmp !isrf 41
        jmp !isrf 42
        jmp !isrf 43
        jmp !isrf 44 [7]
        jmp !isrf 45
        jmp !isrf 46
        jmp !isrf 47
        jmp !isrf 48 [8]
        jmp !isrf 49
        jmp !isrf 50
        jmp !isrf 51
        jmp !isrf 52 [9]
        jmp !isrf 53
        jmp !isrf 54
        jmp !isrf 55
        jmp !isrf 56 [10]
        jmp !isrf 57
        jmp !isrf 58
        jmp !isrf 59
        jmp !isrf 60 [11]
        jmp !isrf 61
        jmp !isrf 62
        jmp !isrf 63
        jmp !isrf 1 [12]
        jmp !isrf 2
        jmp !isrf 3
        jmp !isrf 4
        jmp !isrf 5 [13]
        jmp !isrf 6
        jmp !isrf 7
        jmp !isrf 8
        jmp !isrf 9 [14]
        jmp !isrf 10
        jmp !isrf 11
        jmp !isrf 12
        set page, 2

; Page 2, stride 17.
        jmp !isrf 17
        jmp !isrf 18
        jmp !isrf 19
        jmp !isrf 20
        jmp !isrf 21
        jmp !isrf 22
        jmp !isrf 23
        jmp !isrf 24 [1]
        jmp !isrf 25
        jmp !isrf 26
        jmp !isrf 27
        jmp !isrf 28 [2]
        jmp !isrf 29
        jmp !isrf 30
        jmp !isrf 31
        jmp !isrf 32 [3]
        jmp !isrf 33
        jmp !isrf 34
        jmp !isrf 35
        jmp !isrf 36 [4]
        jmp !isrf 37
        jmp !isrf 38
        jmp !isrf 39
        jmp !isrf 40 [5]
        jmp !isrf 41
        jmp !isrf 42
        jmp !isrf 43
        jmp !isrf 44 [6]
        jmp !isrf 45
        jmp !isrf 46
        jmp !isrf 47
        jmp !isrf 48 [7]
        jmp !isrf 49
        jmp !isrf 50
        jmp !isrf 51
        jmp !isrf 52 [8]
        jmp !isrf 53
        jmp !isrf 54
        jmp !isrf 55
        jmp !isrf 56 [9]
        jmp !isrf 57
        jmp !isrf 58
        jmp !isrf 59
        jmp !isrf 60 [10]
        jmp !isrf 61
        jmp !isrf 62
        jmp !isrf 63
        jmp !isrf 1 [11]
        jmp !isrf 2
        jmp !isrf 3
        jmp !isrf 4
        jmp !isrf 5 [12]
        jmp !isrf 6
        jmp !isrf 7
        jmp !isrf 8
        jmp !isrf 9 [13]
        jmp !isrf 10
        jmp !isrf 11
        jmp !isrf 12
        jmp !isrf 13 [14]
        jmp !isrf 14
        jmp !isrf 15
        jmp !isrf 16
        set page, 3

; Page 3, stride 23.
        jmp !isrf 23
        jmp !isrf 24
        jmp !isrf 25
        jmp !isrf 26
        jmp !isrf 27
        jmp !isrf 28
        jmp !isrf 29
        jmp !isrf 30 [1]
        jmp !isrf 31
        jmp !isrf 32
        jmp !isrf 33
        jmp !isrf 34 [2]
        jmp !isrf 35
        jmp !isrf 36
        jmp !isrf 37
        jmp !isrf 38 [3]
        jmp !isrf 39
        jmp !isrf 40
        jmp !isrf 41
        jmp !isrf 42 [4]
        jmp !isrf 43
        jmp !isrf 44
        jmp !isrf 45
        jmp !isrf 46 [5]
        jmp !isrf 47
        jmp !isrf 48
        jmp !isrf 49
        jmp !isrf 50 [6]
        jmp !isrf 51
        jmp !isrf 52
        jmp !isrf 53
        jmp !isrf 54 [7]
        jmp !isrf 55
        jmp !isrf 56
        jmp !isrf 57
        jmp !isrf 58 [8]
        jmp !isrf 59
        jmp !isrf 60
        jmp !isrf 61
        jmp !isrf 62 [9]
        jmp !isrf 1
        jmp !isrf 2
        jmp !isrf 3
        jmp !isrf 4 [10]
        jmp !isrf 5
        jmp !isrf 6
        jmp !isrf 7
        jmp !isrf 8 [11]
        jmp !isrf 9
        jmp !isrf 10
        jmp !isrf 11
        jmp !isrf 12 [12]
        jmp !isrf 13
        jmp !isrf 14
        jmp !isrf 15
        jmp !isrf 16 [13]
        jmp !isrf 17
        jmp !isrf 18
        jmp !isrf 19
        jmp !isrf 20 [14]
        jmp !isrf 21
        jmp !isrf 22
        set pins, 1
        pull            ; stop here on the empty FIFO
