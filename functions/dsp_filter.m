function y = dsp_filter(h, x)
%DSP_FILTER  Apply a symmetric FIR filter with zero delay (convolution, 'same').
%   Because h is symmetric (linear phase), centering the convolution removes
%   the (order/2)-sample group delay, so output stays time-aligned with input.
y = conv(x(:), h(:), 'same');
end
