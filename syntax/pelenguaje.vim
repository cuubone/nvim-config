" Definir palabras clave para estructuras
syntax keyword peKeyword class if else for while return

" Definir palabras clave para funciones
syntax keyword peFunction def function
syntax keyword peStructure crearNodo conectar 
" --- Patrones Dinámicos ---
syntax region peString start="'" end="'" skip="\\'"
syntax match peComment "//.*$"
    
" Decirle a Neovim a qué grupo de color estándar pertenecen
hi def link peKeyword Keyword
hi def link peFunction Function
hi def link peStructure Structure 
hi def link peString String
hi def link peComment Comment
