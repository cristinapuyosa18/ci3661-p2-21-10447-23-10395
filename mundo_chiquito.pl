:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

:- ensure_loaded([nucleo, mazo, consultas]).