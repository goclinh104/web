using System.Collections.Generic;
using System.Linq;
using MilkTeaStore.Models;

namespace MilkTeaStore.ViewModels
{
    public class CartViewModel
    {
        public List<CartItem> Items { get; set; } = new List<CartItem>();

        public decimal TotalAmount
        {
            get { return Items != null ? Items.Sum(i => i.LineTotal) : 0m; }
        }

        public int TotalQuantity
        {
            get { return Items != null ? Items.Sum(i => i.Quantity) : 0; }
        }
    }
}

